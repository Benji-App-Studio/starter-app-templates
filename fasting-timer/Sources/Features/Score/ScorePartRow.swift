import SwiftUI

struct ScorePartRow: View {
    let part: DailyScore.Part

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: part.symbol)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(part.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(part.detail).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            }
            Spacer()
            Text("\(part.points)/\(part.maximum)")
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(part.points == part.maximum ? Theme.success : Theme.ink)
                .contentTransition(.numericText())
        }
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
