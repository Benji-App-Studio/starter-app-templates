import SwiftUI

/// A question with answer cards. Single choice: tapping another card moves the pick, tapping the
/// picked card clears it. Multiple choice: every card toggles. Continue needs at least one.
struct ChoiceStep: View {
    let step: OnboardingStep
    let options: [OnboardingOption]
    let multi: Bool
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    private var picked: [String] { model.choices(step.id) }

    var body: some View {
        StepScaffold(spacing: Theme.Spacing.lg) {
            QuestionBubble(text: step.text)
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(options) { option in
                    OptionRow(option: option, isSelected: picked.contains(option.id)) {
                        pick(option.id)
                    }
                }
            }
            .padding(.top, Theme.Spacing.xs)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !picked.isEmpty, action: onNext)
        }
        .sensoryFeedback(.selection, trigger: picked)
    }

    private func pick(_ id: String) {
        if multi {
            model.toggleChoice(id, for: step.id)
        } else {
            model.answers[step.id] = picked == [id] ? nil : id
        }
    }
}
