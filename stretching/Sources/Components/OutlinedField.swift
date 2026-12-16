import SwiftUI

/// The look of a form field: an outlined box whose label sits in its top border once it has a
/// value, and inside it as a placeholder until then. It holds no input itself; wrap it in a Button
/// that opens a wheel, or in a Menu.
struct OutlinedField: View {
    let label: String
    let value: String?
    /// A trailing hint of what tapping does, such as "calendar" or "chevron.down".
    var symbol: String?
    var isActive = false
    /// The color behind the field, so the label's notch in the border matches it.
    var background: Color = Theme.background

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Theme.Radius.option) }

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text(value ?? label)
                .font(Theme.Typeface.body)
                .monospacedDigit()
                .foregroundStyle(value == nil ? Theme.muted : Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let symbol {
                Image(systemName: symbol)
                    .font(.body)
                    .foregroundStyle(isActive ? Theme.accent : Theme.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.optionHeight + Theme.Spacing.xxs)
        .background(background, in: shape)
        .overlay {
            shape.strokeBorder(isActive ? Theme.accent : Theme.outline, lineWidth: isActive ? Theme.Stroke.selected : 1)
        }
        .overlay(alignment: .topLeading) {
            if value != nil {
                Text(label)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(isActive ? Theme.accent : Theme.secondary)
                    .lineLimit(1)
                    .padding(.horizontal, Theme.Spacing.xxs)
                    .background(background)
                    .padding(.leading, Theme.Spacing.sm)
                    .alignmentGuide(.top) { dimensions in dimensions[VerticalAlignment.center] }
                    .accessibilityHidden(true)
            }
        }
        .padding(.top, Theme.Spacing.xs)
        .contentShape(shape)
        .animation(Motion.quick, value: isActive)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value ?? "Not set")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
