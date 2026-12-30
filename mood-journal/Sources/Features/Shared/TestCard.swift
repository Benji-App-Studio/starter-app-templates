import SwiftUI

/// A test or quiz in a carousel. Three looks: `.tile` (Home's Test
/// Results: art on a soft grey tile, title centred under it), `.quiz` (a bordered card with a
/// "Quiz • 6 questions" caption, title and a three-line summary) and `.standard` (the Tests tab:
/// art, title, summary and time and length pills). Marks finished and locked tests.
struct TestCard: View {
    enum Style { case standard, tile, quiz }

    let test: TestDefinition
    let isDone: Bool
    let isLocked: Bool
    var showsSummary = true
    var style: Style = .standard

    var body: some View {
        content
            .accessibilityElement(children: .combine)
            .accessibilityValue(isDone ? "Completed" : isLocked ? "Locked" : "")
    }

    @ViewBuilder private var content: some View {
        switch style {
        case .tile: tile
        case .quiz: quiz
        case .standard: standard
        }
    }

    private var tile: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.testTile.width - Theme.Spacing.xl, height: Theme.Size.testTile.width - Theme.Spacing.xl)
                .clipShape(.rect(cornerRadius: Theme.Radius.sheet + 8))
                .overlay(alignment: .topTrailing) { badge }
                .accessibilityHidden(true)
            Text(test.title)
                .font(Theme.Typeface.captionBold)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
                .padding(.horizontal, Theme.Spacing.xs)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(width: Theme.Size.testTile.width, height: Theme.Size.testTile.height)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var quiz: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.quizCard - Theme.Spacing.lg, height: Theme.Size.quizArt)
                .clipShape(.rect(cornerRadius: Theme.Radius.control - 2))
                .overlay(alignment: .topTrailing) { badge }
                .padding(.bottom, Theme.Spacing.xs)
                .accessibilityHidden(true)
            Text("\(test.kind == .quiz ? "Quiz" : "Test") • \(test.questions.count) questions")
                .font(Theme.Typeface.tiny.weight(.medium))
                .foregroundStyle(Theme.flame)
            Text(test.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .lineLimit(2, reservesSpace: true)
            Text(test.summary)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(3, reservesSpace: true)
        }
        .padding(Theme.Spacing.sm - 2)
        .frame(width: Theme.Size.quizCard, alignment: .leading)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline))
    }

    private var standard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(test.cover)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.shelfCard.width, height: Theme.Size.shelfCard.height)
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
                    .lineLimit(3, reservesSpace: true)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                TagPill(text: "\(test.minutes) min")
                TagPill(text: "\(test.questions.count) questions")
            }
        }
        .frame(width: Theme.Size.shelfCard.width, alignment: .leading)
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
