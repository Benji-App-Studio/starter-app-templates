import SwiftUI

/// The ring, the done count in its middle and the perfect-days chip under it.
struct TodayHero: View {
    let due: Int
    let done: Int
    let perfectDays: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            TodayRing(total: due, done: done) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(done, format: .number)
                        .font(Theme.Typeface.numeral)
                        .foregroundStyle(Theme.ink)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(done)))
                    Text(caption)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Today")
            .accessibilityValue(due == 0 ? "Nothing due" : "\(done) of \(due) habits done")

            if perfectDays > 0 {
                StreakChip(text: perfectDays == 1 ? "1 perfect day" : "\(perfectDays) perfect days")
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.step, value: perfectDays)
    }

    private var caption: String {
        if due == 0 { return "nothing due today" }
        return done == due ? "all done today" : "of \(due) today"
    }
}
