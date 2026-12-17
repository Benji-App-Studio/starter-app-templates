import SwiftUI

/// Results: the score and stage, correct / accuracy / incorrect, the best so far, a rating, and
/// what comes next (play again, next workout game, done).
struct ResultsCard: View {
    let runner: GameRunner
    let best: Int
    let step: WorkoutStep?
    @Binding var rating: Int?
    let onPlayAgain: () -> Void
    let onDone: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var stage: ScoreStage { ScoreStage.stage(for: runner.score, in: runner.game) }

    /// Three columns side by side, stacked at accessibility sizes so no word breaks.
    private var statsLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack(spacing: Theme.Spacing.md) {
                GameArt(game: runner.game, size: Theme.Size.thumb)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(runner.game.title)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    Text(runner.game.category.title)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(runner.game.category.color)
                }
                Spacer(minLength: 0)
            }
            VStack(spacing: Theme.Spacing.xs) {
                Text(runner.score, format: .number)
                    .font(Theme.Typeface.score)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .accessibilityIdentifier("results-score")
                Label(stage.title, systemImage: "shield.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(stage.color)
                ProgressView(value: ScoreStage.progress(for: runner.score, in: runner.game))
                    .tint(stage.color)
                Text("Your best: \(best.formatted())")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .card(padding: Theme.Spacing.lg)
            statsLayout {
                stat("Correct", value: runner.correct.formatted(), color: Theme.success)
                accuracyRing
                stat("Incorrect", value: runner.incorrect.formatted(), color: Theme.danger)
            }
            .fixedSize(horizontal: false, vertical: true)
            RatingFaces(rating: $rating)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: doneTitle, action: onDone)
                    .accessibilityIdentifier("results-done")
                if step == nil {
                    LinkButton(title: "Play again", color: Theme.accent, action: onPlayAgain)
                        .accessibilityIdentifier("results-again")
                }
            }
        }
    }

    private var doneTitle: String {
        guard let step else { return "Done" }
        return step.isLast ? "Finish workout" : "Next game (\(step.index + 2) of \(step.total))"
    }

    /// Accuracy drawn as a small ring between the correct and incorrect counts.
    private var accuracyRing: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            ZStack {
                Circle()
                    .stroke(Theme.track, lineWidth: Theme.Stroke.gauge / 2)
                Circle()
                    .trim(from: 0, to: runner.accuracy)
                    .stroke(Theme.success, style: StrokeStyle(lineWidth: Theme.Stroke.gauge / 2, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(runner.accuracy.formatted(.percent.precision(.fractionLength(0))))
                    .font(Theme.Typeface.badge)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(Theme.Spacing.xxs)
            }
            .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            Text("Accuracy")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }

    private func stat(_ title: String, value: String, color: Color) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }
}
