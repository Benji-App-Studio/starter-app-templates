import SwiftUI

/// The moment a round ends: why it ended, the score against the target in a ring, and a new-best
/// badge with confetti when it beat every earlier round.
struct EndCard: View {
    let runner: GameRunner
    let isNewBest: Bool
    let onContinue: () -> Void

    @State private var drawn = false

    private var title: String {
        if runner.game.lives != nil {
            return runner.lives == 0 ? "Out of hearts" : "Every level cleared!"
        }
        return "Time's up!"
    }

    private var fraction: Double {
        runner.target == 0 ? 1 : min(1, Double(runner.score) / Double(runner.target))
    }

    var body: some View {
        ZStack {
            VStack(spacing: Theme.Spacing.lg) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Mascot(pose: runner.reachedTarget || isNewBest ? .cheer : .think, size: Theme.Size.smallArt)
                ZStack {
                    Circle()
                        .stroke(Theme.track, lineWidth: Theme.Stroke.ring)
                    Circle()
                        .trim(from: 0, to: drawn ? fraction : 0)
                        .stroke(runner.game.category.color, style: StrokeStyle(lineWidth: Theme.Stroke.ring, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(runner.score, format: .number)
                            .font(Theme.Typeface.score)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .accessibilityIdentifier("end-score")
                        Text("Target \(runner.target.formatted())")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                }
                .frame(width: Theme.Size.ring, height: Theme.Size.ring)
                .accessibilityElement(children: .combine)
                if isNewBest {
                    Label("New best score", systemImage: "trophy.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onGold)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(Theme.gold, in: .capsule)
                } else if runner.reachedTarget {
                    Label("Target reached", systemImage: "checkmark.seal.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.success)
                }
                PrimaryButton(title: "See results", action: onContinue)
                    .accessibilityIdentifier("end-continue")
            }
            if isNewBest {
                ConfettiView()
            }
        }
        .onAppear { drawn = true }
        .motion(Motion.draw, value: drawn)
    }
}
