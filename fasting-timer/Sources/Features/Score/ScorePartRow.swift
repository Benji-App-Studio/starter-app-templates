import SwiftUI

struct ScorePartRow: View {
    let part: DailyScore.Part
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        layout {
            Image(systemName: part.symbol)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .circle)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(part.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(part.detail).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            }
            if !stacked { Spacer() }
            Text("\(part.points)/\(part.maximum)")
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(part.points == part.maximum ? Theme.success : Theme.ink)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
