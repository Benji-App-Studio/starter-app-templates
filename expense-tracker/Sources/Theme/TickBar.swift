import SwiftUI

/// Progress drawn as a row of vertical ticks, like a tally: filled ticks in green, or red once over.
/// The ticks fill from empty the first time the bar appears, then spring to each new value.
struct TickBar: View {
    /// 0...1 (values above 1 draw full and red).
    let fraction: Double
    var isOver = false
    var height: CGFloat = Theme.Size.tickBar
    var color: Color = Theme.positive

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Double?

    private var clamped: Double { min(max(fraction, 0), 1) }

    var body: some View {
        TickCanvas(fraction: shown ?? 0, fill: isOver ? Theme.over : color)
            .frame(height: height)
            .onAppear {
                guard shown == nil else { return }
                if reduceMotion {
                    shown = clamped
                } else {
                    shown = 0
                    withAnimation(Motion.notes) { shown = clamped }
                }
            }
            .onChange(of: clamped) { _, value in
                withAnimation(reduceMotion ? nil : Motion.notes) { shown = value }
            }
            .accessibilityElement()
            .accessibilityLabel("Progress")
            .accessibilityValue(Text(clamped, format: .percent.precision(.fractionLength(0))))
    }
}
