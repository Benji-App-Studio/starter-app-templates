import SwiftUI

/// "Is this your equipment?": grouped multi-select with round checks, ticked from the location.
/// An empty selection is fine (bodyweight training), so Next stays on.
struct EquipmentStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = OnboardingAnswers.list(model.answer(ProfileKey.equipment))
        QuestionPage(bubble: OnboardingConfig.equipmentBubble) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.equipment) { group in
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text(group.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(group.options) { option in
                            let isOn = selected.contains(option.id)
                            LeadingOptionCard(title: option.label, isSelected: isOn, showsCheck: true) {
                                model.setAnswer(OnboardingAnswers.toggling(option.id, in: selected), for: ProfileKey.equipment)
                            } leading: {
                                Image(systemName: option.symbol ?? "dumbbell.fill")
                                    .font(Theme.Icon.row.weight(.semibold))
                                    .foregroundStyle(isOn ? Theme.select : Theme.muted)
                                    .frame(width: Theme.Size.headerAvatar, height: Theme.Size.headerAvatar)
                                    .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                            }
                        }
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }
}
