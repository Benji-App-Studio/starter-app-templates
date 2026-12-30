import SwiftUI

/// One line from the period's cards: the activity that goes with a higher or a lower mood.
struct InsightCard: View {
    let insight: MoodInsight

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: insight.activity.symbol)
                .font(.system(.callout, weight: .semibold))
                .foregroundStyle(Theme.Tint.sunInk)
                .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                .background(Theme.card, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Your mood is \(insight.isHigher ? "higher" : "lower") on cards with \(insight.activity.title.lowercased())")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("From \(insight.with) cards with it and \(insight.without) without it.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.ink.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card(fill: Theme.Tint.sun)
        .accessibilityElement(children: .combine)
    }
}
