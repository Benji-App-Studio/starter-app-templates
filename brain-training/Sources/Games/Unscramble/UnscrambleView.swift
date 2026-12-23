import SwiftUI

/// The answer slots and the jumbled letters on the board; Clear and Skip underneath.
struct UnscrambleView: View {
    let game: UnscrambleGame
    let isActive: Bool

    @Namespace private var letters
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            VStack(spacing: Theme.Spacing.lg) {
                Text("Spell a \(game.word.count)-letter word")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onBoard)
                    .frame(minHeight: Theme.Size.tapTarget)
                Spacer(minLength: 0)
                row(game.picked, slots: game.word.count, isAnswer: true)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Your word: \(game.answerText.isEmpty ? "empty" : game.answerText)")
                    .modifier(ShakeEffect(shakes: CGFloat(reduceMotion ? 0 : game.wrongTries)))
                Spacer(minLength: 0)
                row(game.pool, slots: game.pool.count, isAnswer: false)
                Spacer(minLength: 0)
            }
            .padding(Theme.Spacing.md)
            .boardPanel()
            .motion(Motion.quick, value: game.picked)
            .motion(Motion.screen, value: game.wrongTries)
            HStack(spacing: Theme.Spacing.sm) {
                secondary("Clear", symbol: "delete.left", id: "word-clear") { game.clear() }
                    .disabled(game.picked.isEmpty)
                secondary("Skip", symbol: "forward.fill", id: "word-skip") { game.skip() }
            }
            .disabled(!isActive)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .id(game.wordID)
    }

    private func row(_ tiles: [LetterTile], slots: Int, isAnswer: Bool) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(tiles) { tile in
                Button { isAnswer ? game.unpick(tile) : game.pick(tile) } label: {
                    Text(String(tile.letter))
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(isAnswer ? Theme.onBoard : Theme.onTile)
                        .frame(width: Theme.Size.letterTile, height: Theme.Size.letterTile)
                        .background(isAnswer ? SkillCategory.words.tile : Color(light: 0xFFFFFF, dark: 0xFFFFFF),
                                    in: .rect(cornerRadius: Theme.Radius.small))
                        .contentShape(.rect(cornerRadius: Theme.Radius.small))
                }
                .buttonStyle(PressStyle())
                .disabled(!isActive)
                .matchedGeometryEffect(id: tile.id, in: letters, isSource: true)
                .accessibilityLabel(String(tile.letter))
                .accessibilityIdentifier(isAnswer ? "answer-letter-\(tile.id)" : "letter-\(tile.id)")
            }
            if isAnswer {
                ForEach(0..<max(0, slots - tiles.count), id: \.self) { _ in
                    RoundedRectangle(cornerRadius: Theme.Radius.small)
                        .strokeBorder(Theme.onBoard.opacity(0.35), style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                        .frame(width: Theme.Size.letterTile, height: Theme.Size.letterTile)
                        .accessibilityHidden(true)
                }
            }
        }
        .frame(minHeight: Theme.Size.letterTile)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    private func secondary(_ title: String, symbol: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.choiceButton)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.row)
                        .strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier(id)
    }
}
