import SwiftUI

/// Today's line over a soft illustration.
struct QuoteCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Daily Quote").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            Image("quote-hills")
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.illustrationSmall)
                .frame(maxWidth: .infinity)
                .clipShape(.rect(cornerRadius: Theme.Radius.control))
                .overlay(alignment: .bottomLeading) {
                    Text(Quotes.today())
                        .font(Theme.Typeface.bodyStrong)
                        .foregroundStyle(Theme.ink)
                        .padding(Theme.Spacing.sm)
                        .background(Theme.surface.opacity(0.85), in: .rect(cornerRadius: Theme.Radius.small))
                        .padding(Theme.Spacing.sm)
                }
                .accessibilityElement(children: .combine)
        }
        .card()
    }
}
