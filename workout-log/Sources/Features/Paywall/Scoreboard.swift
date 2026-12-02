import SwiftUI

/// The paywall's hero, read off the plan the onboarding built: workouts a year at the chosen goal,
/// then the week, the routines and the rest timer as scoreboard cells.
struct Scoreboard: View {
    let plan: StarterPlan
    let goal: Int
    let restSeconds: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: 0) {
                Text(goal * TrainingOptions.weeksPerYear, format: .number)
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.accent)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                Text("workouts a year on your \(plan.splitName) plan")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
            }
            .accessibilityElement(children: .combine)
            StatStrip {
                StatCell(label: "A week", value: "\(goal)", unit: goal == 1 ? "session" : "sessions")
                StatCell(label: "Routines", value: "\(plan.routines.count)")
                StatCell(label: "Rest", value: "\(restSeconds)", unit: "s")
            }
        }
    }
}
