import SwiftUI

/// An envelope while it is being filled.
struct FillDraft: Identifiable, Equatable {
    let id: UUID
    let name: String
    let colorIndex: Int
    var amount: Double

    init(_ category: Category, amount: Double) {
        id = category.id
        name = category.name
        colorIndex = category.colorIndex
        self.amount = amount
    }
}

/// The pile of money and the envelopes it goes into. Each tap on + sends a note from the pile into an
/// envelope; − brings it back. Without a `pool` there is no pile to run out of, only a sum.
struct FillBoard: View {
    @Binding var drafts: [FillDraft]
    let pool: Double?
    /// The first run has not saved these yet, so it hands them over.
    var currency: String?
    var each: String?
    var remove: ((FillDraft) -> Void)?

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var trips: [Trip] = []

    /// A note on its way between the pile and an envelope.
    private struct Trip: Identifiable {
        let id = UUID()
        let envelope: UUID
        let goesIn: Bool
        var progress = 0.0
    }

    private var sum: Double { drafts.reduce(0) { $0 + $1.amount } }
    private var rest: Double? { pool.map { $0 - sum } }
    private var largest: Double { max(drafts.map(\.amount).max() ?? 0, 1) }

    private var step: Double { Money.noteSize(for: pool ?? sum) }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            pile
            if !drafts.isEmpty {
                VStack(spacing: 0) {
                    ForEach($drafts) { $draft in
                        FillRow(draft: $draft, level: draft.amount > 0 ? max(draft.amount / largest, 0.25) : 0, symbol: Money.symbol(currency ?? model.currency),
                                canAdd: rest.map { $0 > 0.004 } ?? true,
                                change: { change(draft.id, by: $0) }, remove: remove.map { action in { action(draft) } })
                        if draft.id != drafts.last?.id { RowRule(inset: 64) }
                    }
                }
                .rowsCard()
            }
        }
        .overlayPreferenceValue(FillAnchors.self) { anchors in
            GeometryReader { proxy in
                if let pile = anchors[FillAnchors.pile] {
                    ForEach(trips) { trip in
                        if let envelope = anchors[trip.envelope] {
                            FillNote(progress: trip.progress, from: trip.goesIn ? proxy[pile] : proxy[envelope],
                                     to: trip.goesIn ? proxy[envelope] : proxy[pile])
                        }
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .sensoryFeedback(.selection, trigger: sum) { _, _ in model.haptics }
    }

    private var pile: some View {
        VStack(spacing: Theme.Spacing.xs) {
            NotePile(part: rest.map { min(max($0 / max(pool ?? 1, 1), 0), 1) } ?? 1)
                .frame(width: 128, height: 74)
                .anchorPreference(key: FillAnchors.self, value: .bounds) { [FillAnchors.pile: $0] }
            VStack(spacing: 0) {
                Text(Money.format(abs(rest ?? sum), code: currency ?? model.currency, decimals: model.decimals))
                    .font(Theme.Typeface.title)
                    .foregroundStyle((rest ?? 0) < -0.004 ? Theme.over : Theme.ink)
                    .contentTransition(reduceMotion ? .opacity : .numericText(value: rest ?? sum))
                Text(pileLine)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .animation(Motion.unlessReduced(Motion.quick, reduceMotion), value: sum)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var pileLine: String {
        guard let rest else { return "in all envelopes, \(each ?? model.frequency.each)" }
        if rest < -0.004 { return "more in the envelopes than you have" }
        return rest < 0.005 ? "left. Everything has a place." : "left to hand out"
    }

    private func change(_ id: UUID, by notes: Int) {
        guard let index = drafts.firstIndex(where: { $0.id == id }) else { return }
        let old = drafts[index].amount
        var new = max(old + step * Double(notes), 0)
        if notes > 0, let rest { new = min(new, old + max(rest, 0)) }
        guard abs(new - old) > 0.001 else { return }
        send(to: id, goesIn: new > old)
        withAnimation(Motion.unlessReduced(Motion.notes, reduceMotion)) { drafts[index].amount = (new * 100).rounded() / 100 }
    }

    private func send(to envelope: UUID, goesIn: Bool) {
        guard !reduceMotion, trips.count < 12 else { return }
        let trip = Trip(envelope: envelope, goesIn: goesIn)
        trips.append(trip)
        withAnimation(.timingCurve(0.35, 0, 0.3, 1, duration: 0.5)) {
            if let index = trips.firstIndex(where: { $0.id == trip.id }) { trips[index].progress = 1 }
        } completion: {
            trips.removeAll { $0.id == trip.id }
        }
    }
}

/// Where the pile and the envelopes are, so a note knows its way.
struct FillAnchors: PreferenceKey {
    static let pile = UUID()
    static let defaultValue: [UUID: Anchor<CGRect>] = [:]
    static func reduce(value: inout [UUID: Anchor<CGRect>], nextValue: () -> [UUID: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// A small heap of notes. It gets flatter as the money is handed out.
struct NotePile: View {
    /// What is still in it, 0...1.
    let part: Double

    var body: some View {
        let count = part > 0.001 ? max(Int((part * 7).rounded(.up)), 1) : 0
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(Theme.shadow)
                .frame(height: 10)
                .blur(radius: 6)
                .padding(.horizontal, 10)
            ForEach(0..<count, id: \.self) { index in
                Banknote()
                    .rotationEffect(.degrees([-7, 5, -2, 8, -5, 3, -1][index]))
                    .offset(x: [-5, 6, 0, 4, -6, 3, 0][index], y: -CGFloat(index) * 3)
                    .transition(.opacity)
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .animation(Motion.quick, value: count)
        .accessibilityHidden(true)
    }
}

private struct FillNote: View, Animatable {
    var progress: Double
    let from: CGRect
    let to: CGRect
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let width = from.width + (to.width * 0.8 - from.width) * progress
        Banknote()
            .frame(width: max(width, 20))
            .rotationEffect(.degrees(sin(progress * .pi) * -14))
            .position(x: from.midX + (to.midX - from.midX) * progress,
                      y: from.midY + (to.midY - from.midY) * progress - sin(progress * .pi) * 24)
            .opacity(progress > 0.9 ? (1 - progress) * 10 : 1)
    }
}
