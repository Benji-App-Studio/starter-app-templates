import SwiftUI

/// A tall card for the "What's New" carousel: the painted cover, then what the collection is.
struct CollectionCard: View {
    let category: PageCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Color.clear
                    .frame(height: 190)
                    .overlay {
                        Image(decorative: category.coverName)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipped()
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Collection")
                        .font(Theme.Typeface.kicker)
                        .foregroundStyle(Theme.accent)
                    Text(category.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Text(category.blurb)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3, reservesSpace: true)
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Theme.surface)
            .clipShape(.rect(cornerRadius: Theme.Radius.card))
            .overlay { RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline) }
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
