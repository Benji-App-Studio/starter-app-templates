import SwiftUI

/// A selectable capsule: mood reasons, categories, filters.
struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.accent : Theme.surface, in: .capsule)
                .overlay(Capsule().stroke(isSelected ? .clear : Theme.hairline, lineWidth: Theme.Line.hairline))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
