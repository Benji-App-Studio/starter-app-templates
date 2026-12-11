import SwiftUI

/// A capsule filter: forest when selected, white otherwise.
struct FilterChip: View {
    let title: String
    var symbol: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                if let symbol {
                    Image(systemName: symbol).font(.footnote.weight(.semibold))
                }
                Text(title)
            }
            .font(Theme.Typeface.subheadline.weight(.medium))
            .foregroundStyle(isSelected ? Theme.onAction : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 38)
            .background(isSelected ? Theme.action : Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(isSelected ? .clear : Theme.hairline) }
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
