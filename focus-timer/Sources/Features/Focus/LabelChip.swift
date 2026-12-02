import SwiftUI

/// One suggestion. Selected, it turns to ink like a pressed key.
struct LabelChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline)
                .lineLimit(1)
                .foregroundStyle(isSelected ? Theme.background : Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .frame(minHeight: Theme.Size.chip)
                .background(isSelected ? Theme.ink : Theme.raised, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isSelected ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
