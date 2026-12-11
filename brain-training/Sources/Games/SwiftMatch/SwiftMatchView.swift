import SwiftUI

/// Swift Match: the card on the board, Got it or No/Yes underneath.
struct SwiftMatchView: View {
    let game: SwiftMatchGame
    let isActive: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SwiftMatchBoard(game: game).boardPanel()
            if game.isFirst {
                PrimaryButton(title: "Got it", isEnabled: isActive) { game.remembered() }
                    .accessibilityIdentifier("answer-gotit")
            } else {
                YesNoButtons(isEnabled: isActive) { game.answer(same: $0) }
            }
        }
    }
}
