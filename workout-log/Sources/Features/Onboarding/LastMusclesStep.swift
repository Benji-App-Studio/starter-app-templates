import SwiftUI

/// "Which muscles did you train last?": multi-select, each with a small body map lighting the muscle.
struct LastMusclesStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = OnboardingAnswers.list(model.answer(ProfileKey.lastMuscles))
        QuestionPage(bubble: OnboardingConfig.musclesBubble) {
            RackStack(spacing: Theme.Spacing.sm) {
                ForEach(OnboardingConfig.muscleOrder) { muscle in
                    let isOn = selected.contains(muscle.rawValue)
                    LeadingOptionCard(title: OnboardingConfig.muscleLabels[muscle] ?? muscle.rawValue,
                                      isSelected: isOn, showsCheck: true) {
                        model.setAnswer(OnboardingAnswers.toggling(muscle.rawValue, in: selected), for: ProfileKey.lastMuscles)
                    } leading: {
                        MuscleTile(muscle: muscle, tint: isOn ? Theme.select : Theme.accent)
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
