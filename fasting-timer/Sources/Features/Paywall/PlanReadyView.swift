import SwiftUI

/// "{Name}, your personal plan is ready!": what the plan includes, the goal date and a projected
/// weight line from now to the goal.
struct PlanReadyView: View {
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences

    private var profile: Profile { model.profile }
    private var weeks: Int { BodyMath.weeksToGoal(from: profile.startWeightKg, to: profile.targetKg) }

    var body: some View {
        StepScaffold(title: "\(profile.name), your personal plan is ready!", centered: true, placement: .center) {
            VStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    check("A \(preferences.plan.id) fasting plan from \(FastFormat.time(FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute)))")
                    check("A daily target of about \(BodyMath.dailyTarget(profile: profile).formatted()) kcal")
                    check("\((Double(profile.waterGoalMl) / 1000).formatted(.number.precision(.fractionLength(1)))) L of water and \(profile.stepGoal.formatted()) steps a day")
                }
                .card(padding: Theme.Spacing.lg)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Reach your goal in \(weeks) weeks")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                    ProjectionChart(start: profile.startWeightKg, target: profile.targetKg, metric: profile.usesMetric,
                                    goalDate: BodyMath.goalDate(from: profile.startWeightKg, to: profile.targetKg))
                        .dynamicTypeSize(...Theme.illustrationTypeLimit)
                    Text("A projection at a steady pace, not a promise.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .card(padding: Theme.Spacing.lg)
            }
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }

    private func check(_ text: String) -> some View {
        Label {
            Text(text).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
        } icon: {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.success)
        }
    }
}
