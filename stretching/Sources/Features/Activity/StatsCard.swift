import SwiftUI

/// The numbers of the chosen range in one card, three in a row.
struct StatsCard: View {
    let stats: StretchStats
    let streak: Int
    let bestStreak: Int
    let showsCalories: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            row {
                value(stats.sessions.count, stats.sessions.count == 1 ? "class" : "classes")
                value(stats.minutes, stats.minutes == 1 ? "minute" : "minutes")
                if showsCalories {
                    value(stats.calories, stats.calories == 1 ? "calorie" : "calories")
                }
            }
            Divider().overlay(Theme.hairline)
            row {
                value(streak, streak == 1 ? "day in a row now" : "days in a row now")
                value(bestStreak, "best run of days")
            }
        }
        .card()
    }

    @ViewBuilder private func row(@ViewBuilder _ content: () -> some View) -> some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm, content: content)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .top, spacing: Theme.Spacing.sm, content: content)
        }
    }

    private func value(_ number: Int, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(number)")
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(number)))
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
