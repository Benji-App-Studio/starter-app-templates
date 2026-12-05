import SwiftUI

/// A saved quote on the dark card, with the book it came from and a share button.
struct QuoteCard: View {
    let quote: BookNote

    private var source: String {
        guard let book = quote.book else { return "" }
        return "\(book.title), \(book.author)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Image(systemName: "quote.opening")
                .font(.title2)
                .foregroundStyle(Theme.gold)
            Text(quote.text)
                .font(Theme.Typeface.title3.italic())
                .foregroundStyle(Theme.onNight)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Text(source)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onNightMuted)
                    .lineLimit(2)
                Spacer(minLength: Theme.Spacing.xs)
                ShareLink(item: source.isEmpty ? "“\(quote.text)”" : "“\(quote.text)” (\(source))") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.onNight)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                }
                .accessibilityLabel("Share quote")
            }
        }
        .card(padding: Theme.Spacing.lg, fill: Theme.night)
    }
}
