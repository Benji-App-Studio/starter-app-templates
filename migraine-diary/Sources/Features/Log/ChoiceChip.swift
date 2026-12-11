import SwiftUI

/// A pill choice in a row of options, like "Just now" or "Still going".
struct ChoiceChip: View {
    let title: String
    var symbol: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let symbol {
                    Image(systemName: symbol)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
            .overlay {
                Capsule().strokeBorder(isSelected ? Color.clear : Theme.hairline, lineWidth: Theme.Stroke.hairline)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .motion(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}
