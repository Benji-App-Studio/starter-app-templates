import SwiftUI

/// One saved round: game, when, score.
struct ResultRow: View {
    let result: GameResult
    var showsGame = false

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if showsGame, let game = result.game {
                GameArt(game: game, size: Theme.Size.iconWell)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(showsGame ? (result.game?.title ?? "Game") : result.playedAt.formatted(.relative(presentation: .named)))
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text(result.score, format: .number)
                .font(Theme.Typeface.headline)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        let accuracy = result.accuracy.formatted(.percent.precision(.fractionLength(0)))
        let prefix = showsGame ? result.playedAt.formatted(.relative(presentation: .named)) + " · " : ""
        return prefix + "\(result.correct) right · \(accuracy) · level \(result.level)"
    }
}
