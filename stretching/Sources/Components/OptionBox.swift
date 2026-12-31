import SwiftUI

/// An answer as an outlined box. A free answer has a thin outline; a chosen one takes a plum outline,
/// plum text and a pale plum wash.
struct OptionBox: View {
    let title: String
    let isSelected: Bool
    /// Where you can choose more than one, a chosen answer has a check.
    var isMulti = false
    var fillsWidth = false
    /// As high as the box next to it.
    var fillsHeight = false
    var minHeight: CGFloat = Theme.Size.optionHeight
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
            .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
            .fontWeight(.medium)
            .padding(.horizontal, sidePadding)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: fillsWidth ? .infinity : nil)
            .frame(minHeight: minHeight, maxHeight: fillsHeight ? .infinity : nil)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? Theme.accent : Theme.outline,
                                   lineWidth: isSelected ? Theme.Stroke.selected : 1)
            }
            .contentShape(shape)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
