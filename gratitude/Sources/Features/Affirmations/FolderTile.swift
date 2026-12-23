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
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.leading)
            Text("\(folder.items.count) \(folder.items.count == 1 ? "affirmation" : "affirmations")")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        // A fixed-size tile: its text stops growing at the default size so words stay whole.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .padding(Theme.Spacing.md)
        .frame(width: Theme.Size.deckCard.width, height: Theme.Size.deckCard.height, alignment: .leading)
        .background(Theme.Pastel.at(folder.tint), in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
