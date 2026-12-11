import SwiftUI

/// The word on the board, No and Yes underneath.
struct InkClashView: View {
    let game: InkClashGame
    let isActive: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Does the word match its ink?")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onBoard)
                    .frame(minHeight: Theme.Size.tapTarget)
                Spacer(minLength: 0)
                Text(game.word.name)
                    .font(Theme.Typeface.prompt)
                    .foregroundStyle(game.ink.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.opacity)
                    .accessibilityLabel("The word \(game.word.name.lowercased()) in \(game.ink.name.lowercased()) ink")
                    .accessibilityIdentifier("ink-word")
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.md)
            .boardPanel()
            .motion(Motion.feedback, value: game.cardID)
            YesNoButtons(isEnabled: isActive) { game.answer($0) }
        }
    }
}
