import SwiftUI

/// One saved round: game, when, score. At accessibility sizes the score moves under the words
/// so every line keeps whole words.
struct ResultRow: View {
    let result: GameResult
    var showsGame = false

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    art
                    details
                    score
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: Theme.Spacing.sm) {
                    art
                    details
                    Spacer(minLength: Theme.Spacing.xs)
                    score
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var art: some View {
        if showsGame, let game = result.game {
            GameArt(game: game, size: Theme.Size.iconWell)
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(showsGame ? (result.game?.title ?? "Game") : result.playedAt.formatted(.relative(presentation: .named)))
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
            Text(detail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private var score: some View {
        Text(result.score, format: .number)
            .font(Theme.Typeface.headline)
            .monospacedDigit()
            .foregroundStyle(Theme.ink)
            .lineLimit(1)
    }

    private var detail: String {
        let accuracy = result.accuracy.formatted(.percent.precision(.fractionLength(0)))
        let prefix = showsGame ? result.playedAt.formatted(.relative(presentation: .named)) + ", " : ""
        return prefix + "\(result.correct) right, \(accuracy), level \(result.level)"
    }
}
