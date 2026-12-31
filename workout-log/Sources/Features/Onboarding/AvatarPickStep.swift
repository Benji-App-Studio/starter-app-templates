import SwiftUI

/// "Pick an avatar": six avatars in two rows of three, the person's own first. Single select; the picked one gets the mint border.
struct AvatarPickStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let selected = model.answer(ProfileKey.avatar)
        QuestionPage(bubble: OnboardingConfig.avatarPickBubble) {
            let avatars = OnboardingConfig.avatars(for: model.profile.sex)
            Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                ForEach(0..<2, id: \.self) { row in
                    GridRow {
                        ForEach(0..<3, id: \.self) { column in
                            let avatar = avatars[row * 3 + column]
                            tile(avatar, isSelected: selected == String(avatar))
                                .racked(1 + row * 3 + column)
                        }
                    }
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
                .padding(Theme.Spacing.xs)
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
