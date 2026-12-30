import SwiftUI

struct AccessoryTile: View {
    let accessory: AvatarAccessory
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Group {
                    if let art = accessory.art {
                        art.image.resizable().scaledToFit()
                    } else {
                        Image(systemName: "nosign").font(.title2).foregroundStyle(Theme.muted)
                    }
                }
                .frame(width: Theme.Size.face, height: Theme.Size.face)
                .opacity(isLocked ? Theme.Fade.locked : 1)
                Text(accessory.title)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(isSelected ? Theme.accentInk : Theme.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Scale.label)
            }
            .padding(Theme.Spacing.xs)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .selectionOutline(isSelected)
            .overlay(alignment: .topTrailing) {
                if isLocked { LockBadge().padding(Theme.Spacing.xxs) }
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(accessory.title)
        .accessibilityHint(isLocked ? "Premium" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
