import SwiftUI

/// A pill that can be selected: command and breed pickers, list filters.
struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .contentShape(.capsule)
                .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
