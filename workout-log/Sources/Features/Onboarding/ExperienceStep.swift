import SwiftUI

/// "How much have you trained before?": four levels, each with 0–3 lit bars. Single select.
struct ExperienceStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let question = OnboardingConfig.experience(name: model.profile.displayName)
        let selected = model.answer(question.id)
        QuestionPage(bubble: question.bubble) {
            RackStack(spacing: Theme.Spacing.sm) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { level, option in
                    LeadingOptionCard(title: option.label, detail: option.detail, isSelected: selected == option.id) {
                        model.setAnswer(option.id, for: question.id)
                    } leading: {
                        LevelBars(level: level, isSelected: selected == option.id)
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
