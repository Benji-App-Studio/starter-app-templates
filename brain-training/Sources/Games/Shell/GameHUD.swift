import SwiftUI

/// The bar over the board: pause, the clock (or hearts), the level and the score.
struct GameHUD: View {
    let runner: GameRunner

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button { runner.pause() } label: {
                Image(systemName: "pause.fill")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.surface, in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Pause")
            .accessibilityIdentifier("game-pause")

            if runner.game.lives != nil {
                hearts
            } else {
                clock
            }
            Spacer(minLength: Theme.Spacing.xs)
            VStack(alignment: .trailing, spacing: 0) {
                Text("Level \(runner.level)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                Text(runner.score, format: .number)
                    .font(Theme.Typeface.stat)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .accessibilityIdentifier("game-score")
            }
            .overlay(alignment: .bottomTrailing) {
                if let feedback = runner.feedback, feedback.isCorrect, feedback.points > 0 {
                    PointsPop(points: feedback.points)
                        .id(feedback.id)
                        .offset(y: Theme.Spacing.lg)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Level \(runner.level), score \(runner.score)")
        }
        .motion(Motion.value, value: runner.score)
        .motion(Motion.value, value: runner.level)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private var clock: some View {
        Label {
            Text(Duration.seconds(runner.secondsLeft), format: .time(pattern: .minuteSecond))
                .monospacedDigit()
                .contentTransition(.numericText(countsDown: true))
        } icon: {
            Image(systemName: "timer")
        }
        .font(Theme.Typeface.headline)
        .foregroundStyle(runner.isLowOnTime ? Theme.danger : Theme.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(height: Theme.Size.tapTarget)
        .background(runner.isLowOnTime ? Theme.dangerSoft : Theme.surface, in: .capsule)
        .motion(Motion.tick, value: runner.secondsLeft)
        .motion(Motion.quick, value: runner.isLowOnTime)
        .accessibilityLabel("\(runner.secondsLeft) seconds left")
    }

    private var hearts: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<(runner.game.lives ?? 0), id: \.self) { index in
                Image(systemName: index < runner.lives ? "heart.fill" : "heart")
                    .foregroundStyle(index < runner.lives ? Theme.danger : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
            }
        }
        .font(Theme.Typeface.headline)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(height: Theme.Size.tapTarget)
        .background(Theme.surface, in: .capsule)
        .motion(Motion.quick, value: runner.lives)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(runner.lives == 1 ? "1 heart left" : "\(runner.lives) hearts left")
    }
}
