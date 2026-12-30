import SwiftData
import SwiftUI

/// Character, background and accessory with a live preview. The crown wins "Royal"; three
/// accessories are Premium.
struct AvatarEditor: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var style = AvatarStyle()

    var body: some View {
        FlowPage(title: "My avatar", leading: .close, onLeading: router.close, buttonTitle: "Choose", onContinue: save) {
            AvatarView(style: style, size: Theme.Size.avatarLarge)
                .frame(maxWidth: .infinity)
                .animation(Motion.reduced(Motion.quick, reduceMotion: reduceMotion), value: style)
            FlowQuestion(text: "Character")
            EvenGrid(columns: typeSize.isAccessibilitySize ? 2 : 4, spacing: Theme.Spacing.xs) {
                ForEach(AvatarCharacter.allCases) { character in
                    FaceTile(title: character.title, art: character.art, isSelected: style.character == character, fillsHeight: true) {
                        style.character = character
                    }
                }
            }
            FlowQuestion(text: "Background")
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(AvatarBackground.allCases) { background in
                    Button {
                        style.background = background
                    } label: {
                        Circle()
                            .fill(background.color)
                            .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                            .overlay {
                                if style.background == background {
                                    Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected * 1.5)
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(background.title)
                    .accessibilityAddTraits(style.background == background ? .isSelected : [])
                }
            }
            FlowQuestion(text: "Accessory")
            EvenGrid(columns: typeSize.isAccessibilitySize ? 2 : 4, spacing: Theme.Spacing.xs) {
                ForEach(AvatarAccessory.allCases) { accessory in
                    AccessoryTile(accessory: accessory, isSelected: style.accessory == accessory,
                                  isLocked: accessory.isPremium && !model.entitled) { pick(accessory) }
                }
            }
        }
        .onAppear { style = model.avatar }
        .sensoryFeedback(.selection, trigger: style)
    }

    private func pick(_ accessory: AvatarAccessory) {
        if accessory.isPremium && !model.entitled {
            router.open(.paywall)
        } else {
            style.accessory = accessory
        }
    }

    private func save() {
        model.avatar = style
        if style.accessory == .crown {
            TrophyAwarder.award(.royal, in: context, celebrations: celebrations)
        }
        router.close()
    }
}
