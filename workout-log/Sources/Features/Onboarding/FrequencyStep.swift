import SwiftUI

/// "How many days a week do you train?": a count from 1 to every day, or specific weekdays
/// (multi-select). Switching clears the other answer so `Profile` reads the right one.
struct FrequencyStep: View {
    @Environment(AppModel.self) private var model
    @Bindable var flow: OnboardingFlow

    var body: some View {
        let count = model.answer(ProfileKey.daysPerWeek)
        let days = OnboardingAnswers.list(model.answer(ProfileKey.specificDays))
        QuestionPage(bubble: OnboardingConfig.frequencyBubble) {
            RackStack(spacing: Theme.Spacing.xs) {
                PillSegment(items: [(false, OnboardingConfig.perWeek), (true, OnboardingConfig.specificDays)],
                            selection: $flow.specificDays)
                    .padding(.bottom, Theme.Spacing.xs)
                if flow.specificDays {
                    ForEach(Array(OnboardingConfig.weekdayNames.enumerated()), id: \.offset) { index, name in
                        let id = String(index + 1)
                        OptionCard(title: name, isSelected: days.contains(id), showsCheck: true) {
                            model.setAnswer(OnboardingAnswers.toggling(id, in: days), for: ProfileKey.specificDays)
                        }
                    }
                } else {
                    ForEach(OnboardingConfig.frequency) { option in
                        OptionCard(title: option.label, trailing: option.trailing, isSelected: count == option.id) {
                            model.setAnswer(option.id, for: ProfileKey.daysPerWeek)
                        }
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: count)
            .sensoryFeedback(.selection, trigger: days)
        }
        .onChange(of: flow.specificDays) { _, specific in
            model.setAnswer(nil, for: specific ? ProfileKey.daysPerWeek : ProfileKey.specificDays)
        }
    }
}
