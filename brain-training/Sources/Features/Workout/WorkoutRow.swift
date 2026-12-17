import SwiftUI

/// One stop on today's path: number or tick, art, name and skill.
struct WorkoutRow: View {
    let game: GameKind
    let number: Int
    let isDone: Bool
    let isNext: Bool

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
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
            GameArt(game: game, size: Theme.Size.thumb)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(game.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(game.category.title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(game.category.color)
            }
            Spacer(minLength: 0)
        }
        .card(padding: Theme.Spacing.sm)
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(isNext ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? "Done" : (isNext ? "Up next" : "To do"))
    }
}
