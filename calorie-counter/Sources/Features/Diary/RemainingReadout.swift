import SwiftUI

/// The middle of the Today and day rings: calories left (or over) in black numerals, then the sum.
struct RemainingReadout: View {
    let totals: Totals
    let target: Int
    let ringSize: CGFloat

    private var remaining: Int { target - totals.calories }
    private var isOver: Bool { remaining < 0 }

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(abs(remaining), format: .number)
                .font(Theme.Typeface.ringNumeral(size: RingGeometry(size: ringSize).numeralSize))
                .monospacedDigit()
                .tracking(Theme.Typeface.numeralTracking)
                .foregroundStyle(isOver ? Theme.over : Theme.ink)
                .contentTransition(.numericText(value: Double(remaining)))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(isOver ? "kcal over" : "kcal left")
                .font(Theme.Typeface.headline)
                .foregroundStyle(isOver ? Theme.over : Theme.ink)
            Text("\(totals.calories.formatted()) of \(target.formatted())")
                .font(Theme.Typeface.gramsSmall)
                .foregroundStyle(Theme.secondary)
                .contentTransition(.numericText(value: Double(totals.calories)))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
