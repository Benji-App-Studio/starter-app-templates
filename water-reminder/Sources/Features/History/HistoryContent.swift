import SwiftData
import SwiftUI

/// This week as seven glasses on the sill, three figures (streak, goal days, average) and every day
/// of the last 30 with how full its glass got. With nothing logged the week still stands there,
/// seven empty glasses, with today's first glass as a row to tap.
struct HistoryContent: View {
    static let days = 30

    let today: String

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Query private var drinks: [Drink]
    @Query private var goals: [DayGoal]

    init(today: String) {
        self.today = today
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
                WeekSection(stats: stats, unit: unit)
                    .padding(.bottom, Theme.Spacing.section)
                if stats.isEmpty {
                    NextGlassRow(title: "Pour today's first glass", unit: unit, action: logGlass)
                } else {
                    HistoryFigures(stats: stats, unit: unit)
                        .padding(.bottom, Theme.Spacing.section)
                    SectionHeader(title: "Day by day", detail: stats.days.count == 1 ? "1 day logged" : "\(stats.days.count) days logged")
                        .padding(.bottom, Theme.Spacing.xs)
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
        .scrollEdgeEffectStyle(.hard, for: .top)
    }

    private func logGlass() {
        log.pour(Volume.glassMl, goalMl: settings.goalMl(answers: model.answers), context: context)
    }
}
