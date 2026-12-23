import SwiftUI

/// "How to play": the game's art, its steps and Got it.
struct HowToCard: View {
    let game: GameKind
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            GameArt(game: game, size: Theme.Size.heroArt * 0.7)
            Text("How to play")
                .font(Theme.Typeface.badge)
                .foregroundStyle(game.category.color)
                .textCase(.uppercase)
            Text(game.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(Array(game.howTo.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Text("\(index + 1)")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                            .dynamicTypeSize(...Theme.denseTypeLimit)
                            .background(game.category.tile, in: .circle)
                        Text(step)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .card(padding: Theme.Spacing.lg)
            PrimaryButton(title: "Got it", action: onDone)
                .accessibilityIdentifier("howto-gotit")
        }
    }
}
