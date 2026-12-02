import SwiftUI

/// The dial above the questions. It stays in place for every step and turns to the answers: the
/// length you pick, the first label for your purpose, the daily goal as dots, and on the plan step
/// it winds up from zero and turns green.
struct OnboardingDial: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    let plan: FocusSettings
    let isBuilding: Bool
    let isWound: Bool

    private var shownMinutes: Int { step.isPlan && !isWound ? 0 : plan.focusMinutes }
    private var showsGoal: Bool { step.question?.id == OnboardingConfig.QuestionID.dailyGoal || step.isPlan }

    private var caption: String {
        if step.question?.id == OnboardingConfig.QuestionID.purpose {
            let labels = LabelSuggestions.suggested(purpose: model.answer(OnboardingConfig.QuestionID.purpose), recent: [])
            return labels.first ?? "minutes"
        }
        if step.question?.id == OnboardingConfig.QuestionID.dailyGoal {
            return "min, \(plan.dailyGoal) a day"
        }
        return "minutes"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            DialView(
                minutes: Double(shownMinutes),
                tint: step.isPlan && !isBuilding ? Theme.breakTone : Theme.accent,
                animation: step.isPlan ? Motion.build : Motion.dial,
                spokenLabel: "Your dial",
                spokenValue: TimeFormat.spokenMinutes(plan.focusMinutes)
            ) {
                DialReading(number: "\(shownMinutes)", caption: caption, numericValue: Double(shownMinutes))
            }
            // Smaller on short phones so the options keep their room above the button.
            .containerRelativeFrame(.vertical) { height, _ in
                min(Theme.Size.onboardingDial, height * Theme.Size.onboardingDialShare)
            }
            // The plan step gets its own dial that starts at zero, instead of this one unwinding to it.
            .id(step.isPlan)

            GoalDots(goal: plan.dailyGoal, done: plan.dailyGoal, size: Theme.Size.goalDotLarge)
                .frame(height: Theme.Size.goalDotLarge)
                .opacity(showsGoal ? 1 : 0)
                .animation(Motion.step, value: showsGoal)
                .accessibilityHidden(!showsGoal)
        }
        .frame(maxWidth: .infinity)
    }
}
