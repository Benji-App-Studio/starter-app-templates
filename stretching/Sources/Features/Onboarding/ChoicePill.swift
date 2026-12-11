import SwiftUI

/// An answer under "Select": outlined when free, filled plum with a check once chosen.
struct ChoicePill: View {
    let title: String
    let isSelected: Bool
    var isMulti = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// A capsule, or a rounded rectangle at the accessibility text sizes, where answers wrap onto
    /// several lines and a capsule's round ends would cut into the text.
    private var shape: AnyShape {
        typeSize.isAccessibilitySize ? AnyShape(.rect(cornerRadius: Theme.Radius.bubble)) : AnyShape(.capsule)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if isMulti || isSelected {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.body.weight(.semibold))
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .multilineTextAlignment(.leading)
            }
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.accent)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(isSelected ? Theme.accent : Theme.surface, in: shape)
            .overlay {
                shape.stroke(Theme.accent, lineWidth: isSelected ? 0 : 1.5)
            }
            .contentShape(shape)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
