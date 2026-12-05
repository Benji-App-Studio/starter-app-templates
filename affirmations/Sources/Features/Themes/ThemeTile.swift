import SwiftUI

/// A portrait preview of a theme: its background with two sample words in its own typeface.
struct ThemeTile: View {
    let theme: CardTheme
    let isSelected: Bool
    var isLocked = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            CardBackdrop(theme: theme, thumbnail: true)
                .aspectRatio(0.68, contentMode: .fit)
                .overlay {
                    CardText(text: "I can", theme: theme, baseSize: 19)
                        .padding(Theme.Spacing.xs)
                        .dynamicTypeSize(...DynamicTypeSize.large)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(isSelected ? Theme.action : Theme.hairline, lineWidth: isSelected ? 3 : 1)
                }
                .overlay(alignment: .topTrailing) {
                    if isSelected {
                        SelectionMark(isSelected: true, size: 22)
                            .padding(Theme.Spacing.xs)
                            .transition(.scale(scale: 0.6).combined(with: .opacity))
                    } else if isLocked {
                        LockBadge()
                            .padding(Theme.Spacing.xs)
                    }
                }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel("\(theme.name) theme\(isLocked ? ", Premium" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
