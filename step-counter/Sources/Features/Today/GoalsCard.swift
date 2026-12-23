import SwiftUI

/// Progress on every goal that is turned on.
struct GoalsCard: View {
    @Environment(Profile.self) private var profile
    @Environment(\.dynamicTypeSize) private var typeSize
    let today: DayActivity?
    let edit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Goals")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                TextLink(title: "Edit", alignment: .trailing, action: edit)
                    .font(Theme.Typeface.callout.weight(.semibold))
            }
            row(.steps, value: Double(today?.steps ?? 0), goal: Double(profile.stepGoal))
            if profile.calorieGoalOn {
                row(.calories, value: today.map { MetricKind.calories.value(of: $0, profile: profile) } ?? 0,
                    goal: Double(profile.calorieGoal))
            }
            if profile.distanceGoalOn {
                let goal = Measurement(value: profile.distanceGoalKm, unit: UnitLength.kilometers)
                    .converted(to: profile.units.distanceUnit).value
                row(.distance, value: today.map { MetricKind.distance.value(of: $0, profile: profile) } ?? 0, goal: goal)
            }
            if !profile.calorieGoalOn && !profile.distanceGoalOn {
                Text("Add a calorie or distance goal in Edit.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card()
    }

    private func row(_ metric: MetricKind, value: Double, goal: Double) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            // At accessibility sizes the numbers go under the name, so neither breaks mid-word.
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                : AnyLayout(HStackLayout())
            layout {
                Label(metric.title, systemImage: metric.symbol)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                if !typeSize.isAccessibilitySize { Spacer() }
                Text("\(metric.format(value)) / \(metric.format(goal)) \(metric.unit(profile))")
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
            Meter(value: goal > 0 ? value / goal : 0, tint: metric.color)
        }
        .accessibilityElement(children: .combine)
    }
}
