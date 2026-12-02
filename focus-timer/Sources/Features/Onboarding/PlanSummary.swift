import SwiftUI

/// The closing step. While the dial winds up it says what is being set, in real numbers from the
/// answers; then it lists the plan.
struct PlanSummary: View {
    @Environment(AppModel.self) private var model
    let plan: FocusSettings
    let isBuilding: Bool
    let title: String
    let note: String

    private var labels: [String] {
        LabelSuggestions.suggested(purpose: model.answer(OnboardingConfig.QuestionID.purpose), recent: [])
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isBuilding {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(OnboardingConfig.buildingTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text("\(plan.focusMinutes) minutes on, \(plan.breakMinutes) off, \(plan.dailyGoal) times a day.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .transition(.opacity)
            } else {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        PlanLine(symbol: "timer", text: "\(plan.focusMinutes)-minute sessions, \(plan.breakMinutes)-minute breaks")
                        PlanLine(
                            symbol: "target",
                            text: "\(plan.dailyGoal) sessions a day, about \(TimeFormat.minutes(plan.focusMinutes * plan.dailyGoal)) of focus"
                        )
                        PlanLine(symbol: "tag", text: "Starting labels: \(labels.prefix(3).joined(separator: ", "))")
                    }
                    Text(note)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
