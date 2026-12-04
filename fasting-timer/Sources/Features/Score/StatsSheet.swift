import SwiftData
import SwiftUI

/// Stats: streak, longest streak, stars, level with XP to the next, fasts and hours.
struct StatsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query private var fasts: [Fast]
    @Query private var logs: [DayLog]
    @Query private var meals: [MealEntry]

    private var achievements: Achievements { Achievements(fasts: fasts, logs: logs, meals: meals, profile: model.profile) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                SheetHeader(title: "Your stats") { dismiss() }
                LevelCard(achievements: achievements)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                    stat("flame.fill", Theme.apricot, "\(achievements.streak)", "Day streak")
                    stat("trophy.fill", Theme.star, "\(achievements.longestStreak)", "Longest streak")
                    stat("star.fill", Theme.star, "\(achievements.stars)", "Stars")
                    stat("checkmark.seal.fill", Theme.success, "\(achievements.completedFasts)", "Goals reached")
                    stat("clock.fill", Theme.accent, "\(achievements.totalHours)h", "Hours fasted")
                    stat("timer", Theme.accent, "\(fasts.count)", "Fasts logged")
                }
                Text("You earn 5 stars for every fast that reaches its goal, and 1 for each day you hit your water goal, your step goal or log a meal.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .presentationDetents([.large])
    }

    private func stat(_ symbol: String, _ color: Color, _ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Image(systemName: symbol).foregroundStyle(color)
            Text(value).font(Theme.Typeface.stat).foregroundStyle(Theme.ink)
            Text(label).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
