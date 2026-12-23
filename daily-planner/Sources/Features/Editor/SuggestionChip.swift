import SwiftUI

/// A ready-made task under the empty title field.
struct SuggestionChip: View {
    let suggestion: TaskSuggestion
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: suggestion.symbol)
                    .foregroundStyle(.tint)
                Text(suggestion.title)
                    .foregroundStyle(Theme.ink)
                Text(DurationText.short(suggestion.duration))
                    .foregroundStyle(Theme.muted)
            }
            .font(Theme.Typeface.subheadline)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.target)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.chip))
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
