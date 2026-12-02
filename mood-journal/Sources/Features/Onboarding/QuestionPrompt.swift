import SwiftUI

/// A question with its answers offered as replies, and below them what the answer changes.
struct QuestionPrompt: View {
    let step: OnboardingStep
    let question: OnboardingQuestion

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let answer = model.answer(question.id)
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            OnboardingTitle(title: step.title, detail: step.body)
            FlowLayout(spacing: Theme.Spacing.xs) {
                ForEach(question.options) { option in
                    ReplyChip(label: option.label, isSelected: answer == option.id) {
                        model.answers[question.id] = option.id
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: answer)
            switch question.id {
            case "focus":
                PromptPreview(answer: answer)
            case "checkInTime":
                SkyArc(
                    angle: answer.flatMap { SkyMetrics.angles[$0] } ?? SkyMetrics.defaultAngle,
                    isNight: answer == "night",
                    tone: tone(for: answer)
                )
                .animation(reduceMotion ? nil : Motion.step, value: answer)
            default:
                EmptyView()
            }
        }
    }

    private func tone(for answer: String?) -> Mood {
        switch answer {
        case "night": .awful
        case "evening": .great
        default: .good
        }
    }
}
