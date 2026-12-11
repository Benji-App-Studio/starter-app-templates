import SwiftUI

/// One big card in the middle; Got it first, then No and Yes.
struct SwiftMatchBoard: View {
    let game: SwiftMatchGame

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(game.isFirst ? "Remember this card" : "Same as the card before?")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onBoard)
                Text("Card \(game.cardID + 1)")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.onBoard.opacity(0.7))
                    .contentTransition(.numericText())
                    .accessibilityIdentifier("match-count")
            }
            .frame(minHeight: Theme.Size.tapTarget)
            Spacer(minLength: 0)
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.tile)
                    .fill(Theme.boardCell)
                Image(systemName: game.current.symbol)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(game.current.tint)
                    .padding(Theme.Spacing.section + Theme.Spacing.md)
            }
            .frame(width: 200, height: 240)
            .id(game.cardID)
            .transition(reduceMotion ? .opacity : .asymmetric(insertion: .offset(x: 40).combined(with: .opacity), removal: .offset(x: -40).combined(with: .opacity)))
            .accessibilityElement()
            .accessibilityLabel("Card: \(game.current.label)")
            .accessibilityIdentifier("match-card")
            Spacer(minLength: 0)
            if !game.isFirst, game.multiplier > 1 {
                Text("Streak ×\(game.multiplier)")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onGold)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.gold, in: .capsule)
            }
        }
        .padding(Theme.Spacing.md)
        .animation(Motion.quick, value: game.cardID)
    }
}
