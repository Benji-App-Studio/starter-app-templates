import SwiftUI

/// An answer as an outlined box. A free answer has a thin outline and quiet text; a chosen one
/// takes a plum outline, plum text and a pale plum wash. In the chat the boxes hug their text and
/// sit on the right, one per line; in forms and lists they fill the width.
struct OptionBox: View {
    let title: String
    let isSelected: Bool
    /// Multi-select answers show a check once chosen, so it reads as "one of several".
    var isMulti = false
    var fillsWidth = false
    /// A past answer in the chat: shown as it was chosen, not tappable.
    var isLocked = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Theme.Radius.option) }

    /// Roomy when the box hugs its text, tight when it shares a row with others.
    private var sidePadding: CGFloat {
        if fillsWidth { return Theme.Spacing.xs }
        return typeSize.isAccessibilitySize ? Theme.Spacing.md : Theme.Spacing.xl + Theme.Spacing.xxs
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if isMulti && isSelected {
                    Image(systemName: "checkmark")
                        .font(.footnote.weight(.bold))
                        .accessibilityHidden(true)
                        .transition(.scale.combined(with: .opacity))
                }
                Text(title)
                    .font(Theme.Typeface.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
            .fontWeight(isSelected ? .medium : .regular)
            .padding(.horizontal, sidePadding)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .frame(minHeight: Theme.Size.optionHeight)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? Theme.accent : Theme.outline,
                                   lineWidth: isSelected ? Theme.Stroke.selected : 1)
            }
            .contentShape(shape)
            .opacity(isLocked && !isSelected ? 0.55 : 1)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .disabled(isLocked)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
