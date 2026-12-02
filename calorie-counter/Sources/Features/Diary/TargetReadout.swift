import SwiftUI

/// The middle of a preview ring (welcome, paywall): the daily target and "kcal a day".
struct TargetReadout: View {
    let target: Int
    let ringSize: CGFloat

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(target, format: .number)
                .font(.system(size: RingGeometry(size: ringSize).numeralSize, weight: .black))
                .monospacedDigit()
                .tracking(-1)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(target)))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text("kcal a day")
                .font(Theme.Typeface.gramsSmall)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}
