import SwiftUI

struct FolderRow: View {
    let folder: Folder

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            DeckIcon(emoji: folder.emoji, art: nil)
            VStack(alignment: .leading, spacing: 2) {
                Text(folder.name)
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
                Text(folder.subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }
}
