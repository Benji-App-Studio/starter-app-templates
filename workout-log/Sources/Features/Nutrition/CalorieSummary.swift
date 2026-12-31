import SwiftUI

/// The calories left for the day in a big ring (goal minus food), with the goal and food beside it.
/// Over the goal, the ring turns record red and the number says how far over.
struct CalorieSummary: View {
    let goal: Int
    let food: Int

    private var remaining: Int { goal - food }

    var body: some View {
        HStack(spacing: Theme.Spacing.xl) {
            ProgressRing(value: goal > 0 ? Double(food) / Double(goal) : 0, tint: remaining < 0 ? Theme.record : Theme.accent) {
                VStack(spacing: Theme.Spacing.hair) {
                    Text(abs(remaining), format: .number)
                        .font(Theme.Typeface.numeralMedium)
                        .foregroundStyle(remaining < 0 ? Theme.record : Theme.ink)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.number)
                    Text(remaining < 0 ? "Over" : "Remaining")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.opacity)
                }
                .padding(Theme.Size.ringStroke)
            }
            .frame(width: Theme.Size.ringLarge, height: Theme.Size.ringLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(remaining < 0 ? "\(-remaining) calories over" : "\(remaining) calories remaining")
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                figure(goal, label: "Goal")
                figure(food, label: "Food")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .animation(Motion.fill, value: food)
    }

    private func figure(_ value: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
            Text(value, format: .number)
                .font(Theme.Typeface.numeralSmall)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .accessibilityElement(children: .combine)
    }
}
