import SwiftUI

/// A colourful tile in the library: art on the skill colour, the name, the skill and the best score.
/// Locked games show a lock and stay tappable (they open the plans).
struct GameTile: View {
    let game: GameKind
    let best: Int
    let isLocked: Bool
    let isGameOfDay: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ZStack(alignment: .topTrailing) {
                Image(game.artName)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.xs)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.Size.tileArt)
                    .accessibilityHidden(true)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(.black.opacity(0.35), in: .circle)
                        .accessibilityHidden(true)
                } else if isGameOfDay {
                    Image(systemName: "sun.max.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.onGold)
                        .frame(width: 28, height: 28)
                        .background(Theme.gold, in: .circle)
                        .accessibilityHidden(true)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(game.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                Label(game.category.title, systemImage: game.category.symbol)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
                Text(best > 0 ? "Best \(best.formatted())" : "Not played yet")
                    .font(Theme.Typeface.small)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(game.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.tile))
        .contentShape(.rect(cornerRadius: Theme.Radius.tile))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(game.title), \(game.category.title)\(isLocked ? ", locked" : "")\(isGameOfDay ? ", game of the day" : "")")
        .accessibilityHint(best > 0 ? "Best score \(best)" : "Not played yet")
    }
}
