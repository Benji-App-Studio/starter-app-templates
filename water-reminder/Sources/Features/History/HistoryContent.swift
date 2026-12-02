import SwiftData
import SwiftUI

/// This week against the goal, three figures (streak, goal days, average) and every day of the
/// last 30 with how full its glass got.
struct HistoryContent: View {
    static let days = 30

    let today: String
    let onShowToday: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Query private var drinks: [Drink]
    @Query private var goals: [DayGoal]

    init(today: String, onShowToday: @escaping () -> Void) {
        self.today = today
        self.onShowToday = onShowToday
        let from = DayKey.adding(-(Self.days - 1), to: today)
        _drinks = Query(filter: #Predicate<Drink> { $0.day >= from && $0.day <= today })
        _goals = Query(filter: #Predicate<DayGoal> { $0.day >= from && $0.day <= today })
    }

    var body: some View {
        let stats = HydrationStats(
            drinks: drinks,
            goals: goals,
            currentGoalMl: settings.goalMl(answers: model.answers),
            today: today
        )
        let unit = settings.unit
        List {
            Group {
                ScreenTitle(title: "History", subtitle: "Last \(Self.days) days")
                    .padding(.top, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.md)
                if stats.isEmpty {
                    EmptyHistoryView(onShowToday: onShowToday)
                } else {
                    WeekSection(stats: stats, unit: unit)
                        .padding(.bottom, Theme.Spacing.section)
                    HistoryFigures(stats: stats, unit: unit)
                        .padding(.bottom, Theme.Spacing.section)
                    Text("Day by day")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .padding(.bottom, Theme.Spacing.xs)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .listRowSeparator(.hidden)
            .plainRow()

            ForEach(stats.days) { summary in
                DayRow(summary: summary, today: today, unit: unit)
            }
            .listRowSeparatorTint(Theme.hairline)
            .plainRow()
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .contentMargins(.bottom, Theme.Spacing.xl, for: .scrollContent)
    }
}
