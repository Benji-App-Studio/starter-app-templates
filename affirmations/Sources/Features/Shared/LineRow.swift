import SwiftUI

/// A saved or found line in a list: the words, an optional small caption, and a heart.
struct LineRow: View {
    let text: String
    var caption: String?
    let isFavorite: Bool
    let onFavorite: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(text)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                if let caption {
                    Text(caption)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(isFavorite ? "Remove from favorites" : "Add to favorites", systemImage: isFavorite ? "heart.fill" : "heart", action: onFavorite)
                .labelStyle(.iconOnly)
                .font(.body)
                .foregroundStyle(isFavorite ? Theme.accent : Theme.muted)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(.borderless)
        }
        .padding(.vertical, Theme.Spacing.xxs)
    }
}
