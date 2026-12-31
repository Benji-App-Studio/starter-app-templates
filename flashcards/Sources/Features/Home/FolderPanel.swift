import SwiftUI

/// A folder on Home: its name, what is waiting, and the first boxes in it standing side by side.
struct FolderPanel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let folder: Folder

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(folder.emoji)
                .font(.system(size: 26))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(folder.subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
            if !typeSize.isAccessibilitySize {
                HStack(alignment: .bottom, spacing: -8) {
                    ForEach(folder.liveDecks.prefix(3)) { deck in
                        DeckIcon(cover: deck.cover, size: 34)
                    }
                }
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: 68)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .contentShape(.rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
