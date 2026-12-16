import SwiftUI

/// A ready-made first task under "Here are some suggestions:": a white tile with a colored icon.
struct SuggestionTile: View {
    let suggestion: TaskSuggestion
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: suggestion.symbol)
                    .font(.title3)
                    .foregroundStyle(suggestion.color.color)
                Text(suggestion.title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: 56)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.hairline),
                                  lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.96))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(Motion.quick, value: isSelected)
    }
}
