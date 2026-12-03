import SwiftUI

/// One line of social proof: five moons, the words, who said it.
struct QuoteCard: View {
    let quote: Quote

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "star.fill")
                }
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.moon)
            .accessibilityHidden(true)
            Text("“\(quote.text)”")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.onSky)
                .fixedSize(horizontal: false, vertical: true)
            Text(quote.author)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onSkySecondary)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
