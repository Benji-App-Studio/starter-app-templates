import SwiftUI

/// Today's featured game, free for everyone on its day.
struct GameOfDayCard: View {
    let game: GameKind
    let best: Int

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side normally; stacked at accessibility sizes so the badge and title keep whole words.
    private var cardLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        cardLayout {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Label("Game of the day", systemImage: "sun.max.fill")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onGold)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.gold, in: .capsule)
                Text(game.title)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(.white)
                Text(game.tagline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
                Text(game.isFree ? "Free to play" : "Free for everyone today")
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }
            if !typeSize.isAccessibilitySize {
                Spacer(minLength: 0)
            }
            Image(game.artName)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.smallArt, height: Theme.Size.smallArt)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.lg)
        .background(game.category.tileGradient, in: .rect(cornerRadius: Theme.Radius.card))
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
