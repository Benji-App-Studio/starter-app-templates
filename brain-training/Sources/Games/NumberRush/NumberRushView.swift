import SwiftUI

/// The sum on the board, four answers underneath.
struct NumberRushView: View {
    let game: NumberRushGame
    let isActive: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Solve it")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onBoard)
                    .frame(minHeight: Theme.Size.tapTarget)
                Spacer(minLength: 0)
                Text("\(game.problem.text) = ?")
                    .font(Theme.Typeface.prompt)
                    .foregroundStyle(Theme.onBoard)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.opacity)
                    .accessibilityIdentifier("math-problem")
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.md)
            .boardPanel()
            .motion(Motion.feedback, value: game.problemID)
            AnswerGrid(options: game.problem.options, isEnabled: isActive) { game.pick($0) }
        }
    }
}
