import SwiftUI

/// Classes, minutes, points, streak and (if tracked) calories for the chosen range.
struct StatGrid: View {
    let stats: StretchStats
    let streak: Int
    let showsCalories: Bool

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
            tile("\(stats.sessions.count)", stats.sessions.count == 1 ? "class" : "classes", "figure.flexibility")
            tile("\(stats.seconds / 60)", "minutes", "clock")
            tile("\(stats.points)", "points", "star")
            tile("\(streak)", streak == 1 ? "day streak" : "days streak", "flame")
            if showsCalories {
                tile("\(stats.calories)", "calories", "bolt.heart")
            }
        }
    }

    private func tile(_ value: String, _ label: String, _ symbol: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(Theme.Typeface.stat)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                Text(label)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
