import SwiftUI

/// One stop on today's path: number or tick, art, name and skill.
struct WorkoutRow: View {
    let game: GameKind
    let number: Int
    let isDone: Bool
    let isNext: Bool

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // The words go under the badge and art so the game's name keeps whole words.
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.md) {
                        badge
                        GameArt(game: game, size: Theme.Size.thumb)
                    }
                    words
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: Theme.Spacing.md) {
                    badge
                    GameArt(game: game, size: Theme.Size.thumb)
                    words
                    Spacer(minLength: 0)
                }
            }
        }
        .card(padding: Theme.Spacing.sm)
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(isNext ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? "Done" : (isNext ? "Up next" : "To do"))
    }

    private var badge: some View {
        ZStack {
            Circle().fill(isDone ? Theme.successFill : (isNext ? Theme.accent : Theme.track))
            if isDone {
                Image(systemName: "checkmark").font(.headline.weight(.bold)).foregroundStyle(.white)
            } else {
                Text("\(number)").font(Theme.Typeface.headline).foregroundStyle(isNext ? Theme.onAccent : Theme.muted)
            }
        }
        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(game.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            Text(game.category.title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(game.category.color)
        }
    }
}
