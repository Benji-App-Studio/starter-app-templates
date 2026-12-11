import SwiftUI

/// A folder in "For You": its colour, name and how many affirmations it holds.
struct FolderTile: View {
    let folder: AffirmationFolder

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: "folder.fill")
                .font(.title2)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Spacer(minLength: 0)
            Text(folder.name)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text("\(folder.items.count) \(folder.items.count == 1 ? "affirmation" : "affirmations")")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.md)
        .frame(width: Theme.Size.deckCard.width, height: Theme.Size.deckCard.height, alignment: .leading)
        .background(Theme.Pastel.at(folder.tint), in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}

/// The first tile in "For You": makes a new folder.
struct NewFolderTile: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 48, height: 48)
                    .background(Theme.accentSoft, in: .circle)
                Text("New folder")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
            .frame(width: Theme.Size.deckCard.width, height: Theme.Size.deckCard.height)
            .background {
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .strokeBorder(Theme.accent.opacity(0.4), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }
}
