import SwiftUI

/// A word you can choose: mood reasons, filters, categories. Chosen ones are full of ink.
struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(isSelected ? Theme.paper : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xxs)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.ink : Theme.paper, in: .rect(cornerRadius: Theme.Size.tapTarget / 2))
                .contentShape(.rect(cornerRadius: Theme.Size.tapTarget / 2))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
