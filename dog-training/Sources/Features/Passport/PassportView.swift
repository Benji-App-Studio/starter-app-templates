import SwiftData
import SwiftUI

/// The training passport as a small book: its cover, the page with the dog's details, then the stamps,
/// one for each finished course. Pages turn on the spine with a swipe or the arrows, and a stamp the
/// person has not seen yet comes down on its page.
struct PassportView: View {
    let issued: Date

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \LessonRecord.completedAt) private var records: [LessonRecord]
    @State private var page = 0
    /// Follows the finger while a page is being turned.
    @GestureState private var pull: Double = 0
    /// The stamps on paper; new ones join while the person looks.
    @State private var pressed: Set<String> = []
    @State private var stampings = 0

    private static let stampsOnPage = 6
    private var stampPages: Int { (Library.courses.count + Self.stampsOnPage - 1) / Self.stampsOnPage }
    private var count: Int { 2 + stampPages }

    /// The day each finished course was finished.
    private var finished: [String: Date] {
        let days = Dictionary(records.map { ($0.lessonID, $0.completedAt) }, uniquingKeysWith: max)
        return Library.courses.reduce(into: [:]) { result, course in
            let own = course.lessons.compactMap { days[$0.id] }
            if own.count == course.lessons.count { result[course.id] = own.max() }
        }
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            GeometryReader { proxy in
                let width = min(proxy.size.width, proxy.size.height * 0.74)
                ZStack {
                    ForEach((0..<count).reversed(), id: \.self) { index in
                        sheet(index)
                            .modifier(BookPage(turned: turned(index), reduceMotion: reduceMotion))
                            .accessibilityHidden(index != page)
                            .allowsHitTesting(index == page)
                    }
                }
                .frame(width: width, height: min(proxy.size.height, width / 0.68))
                .contentShape(.rect)
                .gesture(turning(width: width))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            controls
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background)
        .navigationTitle("Passport")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: page)
        .sensoryFeedback(.impact(weight: .medium), trigger: stampings)
        .onAppear { pressed = Set(finished.keys).intersection(model.seenStamps) }
        .task(id: page) { await pressNewStamps() }
    }

    // MARK: Turning

    /// 0 lies on the right, 1 has been turned over to the left.
    private func turned(_ index: Int) -> Double {
        let base: Double = index < page ? 1 : 0
        if index == page, pull < 0 { return min(-pull, 1) }
        if index == page - 1, pull > 0 { return 1 - min(pull, 1) }
        return base
    }

    private func turning(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($pull) { value, pull, _ in
                let part = value.translation.width / width
                pull = part < 0 ? (page < count - 1 ? max(part, -1) : 0) : (page > 0 ? min(part, 1) : 0)
            }
            .onEnded { value in
                let part = value.predictedEndTranslation.width / width
                if part < -0.35 { turn(to: page + 1) } else if part > 0.35 { turn(to: page - 1) }
            }
    }

    private func turn(to next: Int) {
        guard (0..<count).contains(next) else { return }
        withAnimation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion)) { page = next }
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.lg) {
            ChromeButton(symbol: "chevron.left", label: "Previous page") { turn(to: page - 1) }
                .disabled(page == 0)
            Text(page == 0 ? "Swipe to open" : "Page \(page) of \(count - 1)")
                .font(Theme.Typeface.callout.weight(.medium).monospacedDigit())
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText(value: Double(page)))
                .frame(minWidth: 130)
            ChromeButton(symbol: "chevron.right", label: "Next page") { turn(to: page + 1) }
                .disabled(page == count - 1)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    // MARK: Pages

    @ViewBuilder
    private func sheet(_ index: Int) -> some View {
        switch index {
        case 0: PassportCover(stamps: finished.count)
        case 1: PassportIdentity(issued: issued)
        default:
            let from = (index - 2) * Self.stampsOnPage
            PassportStamps(courses: Array(Library.courses.dropFirst(from).prefix(Self.stampsOnPage)), days: finished, pressed: pressed,
                           isFirst: index == 2)
        }
    }

    /// The new stamps of the open page come down one after the other.
    private func pressNewStamps() async {
        guard page >= 2 else { return }
        let onPage = Library.courses.dropFirst((page - 2) * Self.stampsOnPage).prefix(Self.stampsOnPage).map(\.id)
        let new = onPage.filter { finished[$0] != nil && !pressed.contains($0) }
        guard !new.isEmpty else { return }
        try? await Task.sleep(for: .seconds(0.95))
        for id in new {
            guard !Task.isCancelled else { return }
            withAnimation(Motion.reduced(Motion.stamp, reduceMotion: reduceMotion)) { _ = pressed.insert(id) }
            model.seenStamps.insert(id)
            try? await Task.sleep(for: .seconds(0.2))
            stampings += 1
            try? await Task.sleep(for: .seconds(0.35))
        }
    }
}

/// A page of the book on its spine. Past the upright it shows its bare back until it is gone.
private struct BookPage: ViewModifier, Animatable {
    var turned: Double
    let reduceMotion: Bool

    nonisolated var animatableData: Double {
        get { turned }
        set { turned = newValue }
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                // The back of the page, and the shade that grows as it lifts.
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .fill(turned > 0.5 ? Theme.paperBack : .black.opacity(turned * 0.22))
                    .allowsHitTesting(false)
            }
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .shadow(color: Theme.shadow, radius: turned > 0 && turned < 1 ? 14 : 0, y: 4)
            .rotation3DEffect(.degrees(reduceMotion ? 0 : -168 * turned), axis: (x: 0, y: 1, z: 0), anchor: .leading, perspective: 0.45)
            .opacity(reduceMotion ? 1 - turned : turned > 0.98 ? 0 : 1)
    }
}
