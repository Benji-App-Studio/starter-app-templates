import SwiftUI

/// "Is this your equipment?": grouped multi-select with a 3D thumbnail per item and round checks,
/// ticked from the location.
/// An empty selection is fine (bodyweight training), so Next stays on.
struct EquipmentStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = OnboardingAnswers.list(model.answer(ProfileKey.equipment))
        QuestionPage(bubble: OnboardingConfig.equipmentBubble) {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ForEach(OnboardingConfig.equipment) { group in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(group.title)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(group.options) { option in
                            let isOn = selected.contains(option.id)
                            LeadingOptionCard(title: option.label, isSelected: isOn, showsCheck: true) {
                                model.setAnswer(OnboardingAnswers.toggling(option.id, in: selected), for: ProfileKey.equipment)
                            } leading: {
                                Image("eq-\(option.id)")
                                    .resizable()
                                    .scaledToFit()
                                    .padding(Theme.Spacing.xxs)
                                    .frame(width: Theme.Size.equipmentThumb, height: Theme.Size.equipmentThumb)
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
