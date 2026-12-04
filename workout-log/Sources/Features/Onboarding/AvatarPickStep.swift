import SwiftUI

/// "Pick an avatar": six avatars in a 2 × 3 grid. Single select; the picked one gets the mint border.
struct AvatarPickStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = model.answer(ProfileKey.avatar)
        QuestionPage(bubble: OnboardingConfig.avatarPickBubble) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.md),
                                GridItem(.flexible(), spacing: Theme.Spacing.md)],
                      spacing: Theme.Spacing.md) {
                ForEach(1...OnboardingConfig.avatarCount, id: \.self) { avatar in
                    tile(avatar, isSelected: selected == String(avatar))
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }

    private func tile(_ avatar: Int, isSelected: Bool) -> some View {
        Button {
            model.setAnswer(String(avatar), for: ProfileKey.avatar)
        } label: {
            Image("avatar-\(avatar)")
                .resizable()
                .scaledToFit()
                .padding(Theme.Spacing.sm)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.avatarTile, maxHeight: Theme.Size.avatarTile)
                .background(isSelected ? Theme.selectTint : Theme.surface, in: .rect(cornerRadius: Theme.Radius.hero))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.hero)
                        .strokeBorder(isSelected ? Theme.select : Theme.hairline,
                                      lineWidth: isSelected ? Theme.Size.selectBorder : Theme.Line.hairline)
                }
                .contentShape(.rect(cornerRadius: Theme.Radius.hero))
                .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(CardPressStyle())
        .accessibilityLabel("Avatar \(avatar)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
