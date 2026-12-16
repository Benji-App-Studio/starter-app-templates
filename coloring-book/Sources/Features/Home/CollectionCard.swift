import SwiftUI

/// A tall card for the "What's New" carousel: the painted cover, then what the collection is.
struct CollectionCard: View {
    let category: PageCategory
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let frame: CGFloat = 6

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
                        .lineLimit(dynamicTypeSize.isAccessibilitySize ? 8 : 3, reservesSpace: true)
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card - frame))
            .clipShape(.rect(cornerRadius: Theme.Radius.card - frame))
            // A thick frame in the collection's own two colors, like a book jacket's band.
            .padding(frame)
            .background(
                LinearGradient(colors: category.tint.map { Color(hex: $0) }, startPoint: .topLeading, endPoint: .bottomTrailing),
                in: .rect(cornerRadius: Theme.Radius.card)
            )
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
