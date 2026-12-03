import SwiftUI

/// Five stars, a short review and its author, on a soft card.
struct ReviewCard: View {
    let review: Review

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "star.fill")
                }
            }
            .font(.system(size: 18))
            .foregroundStyle(Theme.accent)
            .accessibilityLabel("Five stars")
            Text(review.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(review.text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("– \(review.author)")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.lg)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
