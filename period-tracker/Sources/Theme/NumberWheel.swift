import SwiftUI

/// The big onboarding wheel for a birth year or a number of days: five rows of large rounded
/// numerals that fade and shrink away from the middle, and a pale pink band behind the chosen one,
/// which turns pink and bold with its unit beside it. Snaps row by row. VoiceOver adjusts it with
/// swipe up and down.
struct NumberWheel: View {
    let label: String
    let values: [Int]
    @Binding var selection: Int
    var unit: String?
    @State private var centered: Int?
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize = Theme.Size.wheelNumber
    @ScaledMetric(relativeTo: .largeTitle) private var rowHeight = Theme.Size.wheelRow
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let visibleRows: CGFloat = 5

    init(label: String, values: [Int], selection: Binding<Int>, unit: String? = nil) {
        self.label = label
        self.values = values
        self._selection = selection
        self.unit = unit
        self._centered = State(initialValue: selection.wrappedValue)
    }

    var body: some View {
        ScrollViewReader { proxy in
            wheel
                .onAppear { proxy.scrollTo(selection, anchor: .center) }
        }
        .frame(height: rowHeight * visibleRows)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.row)
                .fill(Theme.accentSoft)
                .frame(height: rowHeight - Theme.Spacing.xs)
        }
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black, location: 0.3),
                    .init(color: .black, location: 0.7),
                    .init(color: .clear, location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
        }
        .onChange(of: centered) { _, value in
            if let value, value != selection { selection = value }
        }
        .onChange(of: selection) { _, value in
            if value != centered { centered = value }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(spoken(selection))
        .accessibilityAdjustableAction { direction in
            guard let index = values.firstIndex(of: selection) else { return }
            switch direction {
            case .increment: if index + 1 < values.count { move(to: values[index + 1]) }
            case .decrement: if index > 0 { move(to: values[index - 1]) }
            @unknown default: break
            }
        }
    }

    /// The scrolling column itself, exactly five rows tall so its centre is the band's centre.
    private var wheel: some View {
        ScrollView(.vertical) {
            VStack(spacing: 0) {
                ForEach(values, id: \.self) { value in
                    row(value)
                        .frame(maxWidth: .infinity)
                        .frame(height: rowHeight)
                        .contentShape(.rect)
                        .onTapGesture { move(to: value) }
                        .scrollTransition(axis: .vertical) { content, phase in
                            content
                                .opacity(1 - min(abs(phase.value), 1) * 0.55)
                                .scaleEffect(1 - min(abs(phase.value), 1) * 0.18)
                        }
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.vertical, rowHeight * (visibleRows - 1) / 2, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $centered, anchor: .center)
        .scrollIndicators(.hidden)
        .frame(height: rowHeight * visibleRows)
    }

    private func row(_ value: Int) -> some View {
        let isSelected = value == centered
        return HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Text(String(value))
                .font(Theme.Typeface.wheel(numberSize))
                .monospacedDigit()
                .foregroundStyle(isSelected ? Theme.accent : Theme.muted.opacity(0.55))
            if let unit, isSelected {
                Text(unit)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: isSelected)
    }

    private func move(to value: Int) {
        withAnimation(Motion.animation(Motion.value, reduceMotion: reduceMotion)) {
            centered = value
        }
    }

    private func spoken(_ value: Int) -> String {
        guard let unit else { return String(value) }
        return "\(value) \(unit)"
    }
}
