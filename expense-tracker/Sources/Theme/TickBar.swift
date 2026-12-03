import SwiftUI

/// Progress drawn as a row of vertical ticks, like a tally: filled ticks in green, or red once over.
struct TickBar: View {
    /// 0...1 (values above 1 draw full and red).
    let fraction: Double
    var isOver = false
    var height: CGFloat = Theme.Size.tickBar
    var color: Color = Theme.positive

    var body: some View {
        let fill = isOver ? Theme.over : color
        let track = Theme.track
        let clamped = min(max(fraction, 0), 1)
        Canvas { context, size in
            let step = Theme.Stroke.tick + Theme.Stroke.tickGap
            let count = max(Int((size.width + Theme.Stroke.tickGap) / step), 1)
            let filled = Int((Double(count) * clamped).rounded())
            for index in 0..<count {
                let x = CGFloat(index) * step
                let rect = CGRect(x: x, y: 0, width: Theme.Stroke.tick, height: size.height)
                context.fill(Path(roundedRect: rect, cornerRadius: Theme.Stroke.tick / 2),
                             with: .color(index < filled ? fill : track))
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue(Text(clamped, format: .percent.precision(.fractionLength(0))))
    }
}
