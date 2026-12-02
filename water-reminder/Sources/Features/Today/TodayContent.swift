import SwiftData
import SwiftUI

/// The Today screen for one day: the header, the glass with its scale and today's total, the day's
/// glasses on the sill with the next one as a row to tap, and every drink logged with where it took
/// the day. An empty day still shows the whole plan: the scale up to the goal, every glass standing
/// empty, and "Pour your first glass".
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
        let plan = GlassPlan(totalMl: totalMl, goalMl: goalMl)
        let before = Self.runningTotals(drinks)
        List {
            Group {
                TodayHeader(settings: settings, onShowReminders: onShowReminders)
                    .padding(.top, Theme.Spacing.xs)
                TodayHero(totalMl: totalMl, goalMl: goalMl, unit: settings.unit, lastPour: log.lastPour)
                    .padding(.vertical, Theme.Spacing.xl)
                DayGlasses(plan: plan, unit: settings.unit)
                    .padding(.bottom, Theme.Spacing.md)
                if let next = plan.nextNumber {
                    NextGlassRow(
                        title: drinks.isEmpty ? "Pour your first glass" : "Pour glass \(next) of \(plan.count)",
                        unit: settings.unit,
                        action: logGlass
                    )
                    .transition(.opacity)
                }
                if !drinks.isEmpty {
                    SectionHeader(title: "Logged today", detail: drinks.count == 1 ? "1 drink" : "\(drinks.count) drinks")
                        .padding(.top, Theme.Spacing.section)
                        .padding(.bottom, Theme.Spacing.xs)
                }
            }
            .listRowSeparator(.hidden)
            .plainRow()

            ForEach(drinks) { drink in
                DrinkRow(
                    drink: drink,
                    beforeMl: before[drink.persistentModelID] ?? 0,
                    goalMl: goalMl,
                    unit: settings.unit
                ) { remove(drink) }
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
        .scrollEdgeEffectStyle(.hard, for: .top)
    }

    /// What had been drunk today before each drink, keyed by drink. `drinks` is newest first.
    private static func runningTotals(_ drinks: [Drink]) -> [PersistentIdentifier: Int] {
        var totals: [PersistentIdentifier: Int] = [:]
        var sum = 0
        for drink in drinks.reversed() {
            totals[drink.persistentModelID] = sum
            sum += drink.amountMl
        }
        return totals
    }

    private func remove(_ drink: Drink) {
        log.remove(drink, context: context)
    }

    private func logGlass() {
        log.pour(Volume.glassMl, goalMl: settings.goalMl(answers: model.answers), context: context)
    }
}
