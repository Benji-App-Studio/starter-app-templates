import SwiftUI

/// A ready-made task under the empty title field of the task sheet: its icon in color, the
/// usual length, and the title.
struct SuggestionRow: View {
    let suggestion: TaskSuggestion
    var detail: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: suggestion.symbol)
                    .font(.title3)
                    .foregroundStyle(suggestion.color.color)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text(detail ?? DurationText.long(suggestion.duration))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    Text(suggestion.title)
                        .font(Theme.Typeface.body.weight(.medium))
                        .foregroundStyle(Theme.ink)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(Theme.sunk.opacity(0.7), in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.98))
    }
}
