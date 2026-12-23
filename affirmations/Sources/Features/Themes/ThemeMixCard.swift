import SwiftUI

/// A landscape card for a theme mix: its first theme as the picture, the name across it.
struct ThemeMixCard: View {
    let mix: ThemeMix
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardBackdrop(theme: mix.cover, thumbnail: true)
                .frame(width: 168, height: 92)
                .overlay {
                    Text(mix.name)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(mix.cover.textColor)
                        .shadow(color: .black.opacity(mix.cover.lightText ? 0.35 : 0), radius: 5, y: 1)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isSelected ? Theme.action : Theme.hairline, lineWidth: isSelected ? 3 : 1)
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        SelectionMark(isSelected: true, size: 22).padding(Theme.Spacing.xs)
                    } else if isLocked {
                        LockBadge().padding(Theme.Spacing.xs)
                    }
                }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("\(mix.name) mix, \(mix.themes.count) themes\(isLocked ? ", Premium" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
