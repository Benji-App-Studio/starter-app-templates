import SwiftUI

/// A test or quiz in a carousel: art, title, two lines, time and length. Marks finished and
/// locked tests.
struct TestCard: View {
    let test: TestDefinition
    let isDone: Bool
    let isLocked: Bool
    var showsSummary = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.carouselCard * 1.25, height: Theme.Size.carouselCard * 0.85)
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
                .overlay(alignment: .topTrailing) { badge }
                .accessibilityHidden(true)
            Text(test.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
            if showsSummary {
                Text(test.summary)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                TagPill(text: "\(test.minutes) min", symbol: "clock")
                TagPill(text: "\(test.questions.count) q")
            }
        }
        .frame(width: Theme.Size.carouselCard * 1.25)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? "Completed" : isLocked ? "Locked" : "")
    }

    @ViewBuilder
    private var badge: some View {
        if isDone {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.white, Theme.success)
                .padding(Theme.Spacing.xs)
        } else if isLocked {
            Image(systemName: "lock.fill")
                .font(.footnote)
                .foregroundStyle(Theme.ink)
                .padding(Theme.Spacing.xs)
                .background(.thinMaterial, in: .circle)
                .padding(Theme.Spacing.xs)
        }
    }
}
