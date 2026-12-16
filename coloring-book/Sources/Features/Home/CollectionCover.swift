import SwiftUI

/// A collection as a painted book cover, taller than wide, with its name under it.
struct CollectionCover: View {
    let category: PageCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Color.clear
                    .aspectRatio(3 / 4, contentMode: .fit)
                    .overlay {
                        Image(decorative: category.coverName)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                    .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline) }
                Text(category.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            // The cover fills past its frame before it is clipped; taps stay inside the tile.
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(category.title) collection")
    }
}
