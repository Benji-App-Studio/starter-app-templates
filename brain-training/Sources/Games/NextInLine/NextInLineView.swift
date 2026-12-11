import SwiftUI

/// The row of numbers and a question mark on the board, four answers underneath.
struct NextInLineView: View {
    let game: NextInLineGame
    let isActive: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.lg) {
                Text("What comes next?")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onBoard)
                    .frame(minHeight: Theme.Size.tapTarget)
                Spacer(minLength: 0)
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(game.sequence.terms.enumerated()), id: \.offset) { _, term in
                        chip(Text(term, format: .number), fill: Theme.boardCell)
                    }
                    chip(Text("?"), fill: SkillCategory.logic.color)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(game.sequence.terms.map(String.init).joined(separator: ", ") + ", then what?")
                .accessibilityIdentifier("sequence")
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.md)
            .boardPanel()
            .motion(Motion.feedback, value: game.sequenceID)
            AnswerGrid(options: game.sequence.options, isEnabled: isActive) { game.pick($0) }
        }
    }

    private func chip(_ text: Text, fill: Color) -> some View {
        text
            .font(Theme.Typeface.title2)
            .monospacedDigit()
            .foregroundStyle(Theme.onBoard)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.answerHeight)
            .background(fill, in: .rect(cornerRadius: Theme.Radius.small))
    }
}
