import SwiftUI

/// Classes, minutes, points, streak and (if tracked) calories for the chosen range.
struct StatGrid: View {
    let stats: StretchStats
    let streak: Int
    let showsCalories: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Two tiles a row, one at the accessibility text sizes so labels never break mid-word.
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.flexible())]
            : [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())]
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
            tile("\(stats.sessions.count)", stats.sessions.count == 1 ? "class" : "classes", "figure.flexibility")
            tile("\(stats.seconds / 60)", stats.seconds / 60 == 1 ? "minute" : "minutes", "clock")
            tile("\(stats.points)", stats.points == 1 ? "point" : "points", "star")
            tile("\(streak)", "day streak", "flame")
            if showsCalories {
                tile("\(stats.calories)", stats.calories == 1 ? "calorie" : "calories", "bolt.heart")
            }
        }
    }

    private func tile(_ value: String, _ label: String, _ symbol: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(.title3)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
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
