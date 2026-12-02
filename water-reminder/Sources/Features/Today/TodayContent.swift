import SwiftData
import SwiftUI

/// The Today screen for one day: the header, the glass with today's total, and every drink logged.
struct TodayContent: View {
    let onShowReminders: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(DrinkLog.self) private var log
    @Environment(\.modelContext) private var context
    @Query private var drinks: [Drink]

    init(day: String, onShowReminders: @escaping () -> Void) {
        self.onShowReminders = onShowReminders
        _drinks = Query(
            filter: #Predicate<Drink> { $0.day == day },
            sort: \Drink.loggedAt,
            order: .reverse,
            animation: Motion.step
        )
    }

    var body: some View {
        let goalMl = settings.goalMl(answers: model.answers)
        let totalMl = drinks.reduce(0) { $0 + $1.amountMl }
        List {
            Group {
                TodayHeader(settings: settings, onShowReminders: onShowReminders)
                    .padding(.top, Theme.Spacing.xs)
                TodayHero(totalMl: totalMl, goalMl: goalMl, unit: settings.unit, lastPour: log.lastPour)
                    .padding(.vertical, Theme.Spacing.xl)
                Text("Logged today")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.bottom, Theme.Spacing.xs)
                if drinks.isEmpty {
                    EmptyLogView(unit: settings.unit, onLogGlass: logGlass)
                }
            }
            .listRowSeparator(.hidden)
            .plainRow()

            ForEach(drinks) { drink in
                DrinkRow(drink: drink, unit: settings.unit) { remove(drink) }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button("Delete", systemImage: "trash", role: .destructive) { remove(drink) }
                    }
            }
            .listRowSeparatorTint(Theme.hairline)
            .plainRow()
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .contentMargins(.bottom, Theme.Spacing.xl, for: .scrollContent)
    }

    private func remove(_ drink: Drink) {
        log.remove(drink, context: context)
    }

    private func logGlass() {
        log.pour(Volume.glassMl, goalMl: settings.goalMl(answers: model.answers), context: context)
    }
}
