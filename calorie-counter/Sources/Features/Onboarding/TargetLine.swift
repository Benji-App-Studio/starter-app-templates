import SwiftUI

/// The bottom line of a question section: the daily target the answers so far add up to, updating
/// as an answer is picked.
struct TargetLine: View {
    let target: Int

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            LabelRule(weight: Theme.Rule.medium)
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Text("Daily target")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.sm)
                Text(target, format: .number)
                    .font(Theme.Typeface.figureLarge)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(target)))
                Text("kcal")
                    .font(Theme.Typeface.grams)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .animation(Motion.step, value: target)
        .accessibilityElement(children: .combine)
    }
}
