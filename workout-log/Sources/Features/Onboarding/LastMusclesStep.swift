import SwiftUI

/// "Which muscles did you train last?": multi-select, each with a small body map lighting the muscle.
struct LastMusclesStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = OnboardingAnswers.list(model.answer(ProfileKey.lastMuscles))
        QuestionPage(bubble: OnboardingConfig.musclesBubble) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.muscleOrder) { muscle in
                    let isOn = selected.contains(muscle.rawValue)
                    LeadingOptionCard(title: OnboardingConfig.muscleLabels[muscle] ?? muscle.rawValue,
                                      isSelected: isOn, showsCheck: true) {
                        model.setAnswer(OnboardingAnswers.toggling(muscle.rawValue, in: selected), for: ProfileKey.lastMuscles)
                    } leading: {
                        BodyMap(height: Theme.Size.muscleIcon, showsFront: muscle != .back, showsBack: muscle == .back) { part in
                            part == muscle ? (isOn ? Theme.select : Theme.accent) : Theme.bodyBase
                        }
                        .frame(minWidth: Theme.Size.muscleIcon)
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
