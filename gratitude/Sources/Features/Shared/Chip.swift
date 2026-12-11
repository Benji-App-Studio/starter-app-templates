import SwiftUI

/// A tappable suggestion pill. Filled with the accent when it matches the current choice.
struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget - 4)
                .background(isSelected ? Theme.accent : Theme.raised, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.hairline) }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
