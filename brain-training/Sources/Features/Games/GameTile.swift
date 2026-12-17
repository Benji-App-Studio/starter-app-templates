import SwiftUI

/// A colourful tile in the library: big art on the skill colour, the name and the skill, and a
/// badge in the corner (a lock, today's sun, or the best score). Locked games stay tappable (they
/// open the plans).
struct GameTile: View {
    let game: GameKind
    let best: Int
    let isLocked: Bool
    let isGameOfDay: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Image(decorative: game.artName)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.tileArt + Theme.Spacing.xs)
                // Starts below the corner badge, so the two never overlap.
                .padding(.top, Theme.Spacing.lg)
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(game.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Label(game.category.title, systemImage: game.category.symbol)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(game.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.tile))
        .overlay(alignment: .topTrailing) {
            badge
                .padding(Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.tile))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(game.title), \(game.category.title)\(isLocked ? ", locked" : "")\(isGameOfDay ? ", game of the day" : "")")
        .accessibilityHint(best > 0 ? "Best score \(best)" : "Not played yet")
    }

    @ViewBuilder
    private var badge: some View {
        if isLocked {
            Image(systemName: "lock.fill")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: Theme.Size.icon + Theme.Spacing.xxs, height: Theme.Size.icon + Theme.Spacing.xxs)
                .background(.black.opacity(0.35), in: .circle)
        } else if isGameOfDay {
            Image(systemName: "sun.max.fill")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.onGold)
                .frame(width: Theme.Size.icon + Theme.Spacing.xxs, height: Theme.Size.icon + Theme.Spacing.xxs)
                .background(Theme.gold, in: .circle)
        } else if best > 0 {
            Label(best.formatted(), systemImage: "trophy.fill")
                .font(Theme.Typeface.badge)
                .monospacedDigit()
                .foregroundStyle(.white)
                .padding(.horizontal, Theme.Spacing.xs)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(.black.opacity(0.25), in: .capsule)
        }
    }
}
