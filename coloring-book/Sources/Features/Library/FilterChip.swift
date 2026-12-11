import SwiftUI

/// A chip in the Library's row of collections. The selected one is filled with the accent.
struct FilterChip: View {
    let title: String
    var systemImage: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.footnote.weight(.semibold))
                }
                Text(title)
                    .font(Theme.Typeface.callout.weight(.semibold))
            }
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tap)
            .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(isSelected ? .clear : Theme.hairline) }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
