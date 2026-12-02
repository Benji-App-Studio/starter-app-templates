import SwiftUI

/// The glass that is the progress (a quarter fuller with each step) and the goal it is working
/// towards, which updates as the answers come in.
struct GoalPreview: View {
    let step: OnboardingStep
    let stepNumber: Int
    let stepCount: Int
    let level: Double
    let lastPour: Date?
    let isBuilding: Bool

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings

    private var goalMl: Int { GoalMath.recommendedGoalMl(answers: model.answers) }
    private var hasAnswers: Bool { !model.answers.isEmpty }

    private var caption: String {
        if step.isPlan { return isBuilding ? "Your goal so far" : "Your daily goal" }
        return hasAnswers ? "Your goal so far" : "Starting estimate"
    }

    private var detail: String {
        if step.isPlan {
            let glasses = Int((Double(goalMl) / Double(Volume.glassMl)).rounded())
            return "About \(glasses) glasses of \(Volume.amount(Volume.glassMl, in: settings.unit))"
        }
        return "A day, updates as you answer"
    }

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            WaterGlass(level: level, lastPour: lastPour)
                .frame(width: Theme.Size.onboardingGlass)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(caption)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                    .contentTransition(.opacity)
                Text(Volume.amount(goalMl, in: settings.unit))
                    .font(Theme.Typeface.numeralLarge)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: Double(goalMl)))
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                Text(detail)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.line)
                    .contentTransition(.opacity)
            }
            .animation(Motion.step, value: goalMl)
            .animation(Motion.step, value: caption)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(stepNumber) of \(stepCount). \(caption), \(Volume.amount(goalMl, in: settings.unit)). \(detail)")
    }
}
