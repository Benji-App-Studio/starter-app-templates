import SwiftData
import SwiftUI

/// One day printed as a label: the header, the week strip (today only), the rings with their
/// legend, then the meals. Shared by Today and the day detail screen.
///
/// The rings show `shown`, not the live query: logging happens in a sheet, so the totals settle
/// while the sheet is still on screen. While `isLogging` is set (from opening the sheet until its
/// `onDismiss`), `shown` holds still; it catches up in `onDismiss`, so the rings visibly trim to
/// their new value. A swipe-delete updates them at once.
struct DayLabel: View {
    let day: Int
    let isToday: Bool
    var onOpenDay: (Int) -> Void = { _ in }

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var logs: [FoodLog]
    @State private var shown: Totals?
    @State private var request: LogRequest?
    @State private var isLogging = false
    @State private var notice: Notice?

    init(day: Int, isToday: Bool, onOpenDay: @escaping (Int) -> Void = { _ in }) {
        self.day = day
        self.isToday = isToday
        self.onOpenDay = onOpenDay
        _logs = Query(filter: #Predicate<FoodLog> { $0.day == day }, sort: \FoodLog.createdAt)
    }

    private var totals: Totals { Totals(logs) }
    private var logsByMeal: [Meal: [FoodLog]] { Dictionary(grouping: logs, by: \.meal) }
    private var displayed: Totals { shown ?? totals }
    private var ringSize: CGFloat { isToday ? Theme.Size.heroRing : Theme.Size.dayRing }

    var body: some View {
        List {
            DiaryHeader(
                title: isToday ? "Today" : DayKey.title(for: day, long: true),
                subtitle: isToday ? Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()) : nil
            )
            .labelRow(top: Theme.Spacing.xs)

            if isToday {
                WeekStrip(today: day, target: model.dailyTarget, onSelect: onOpenDay)
                    .labelRow(top: Theme.Spacing.md)
            }

            VStack(spacing: Theme.Spacing.lg) {
                CalorieRings(size: ringSize, totals: displayed, target: model.dailyTarget, macroTargets: model.macroTargets) {
                    RemainingReadout(totals: displayed, target: model.dailyTarget, ringSize: ringSize)
                }
                .frame(maxWidth: .infinity)
                VStack(spacing: Theme.Spacing.sm) {
                    LabelRule(color: Theme.hairline)
                    MacroLegend(eaten: displayed.macros, targets: model.macroTargets)
                }
            }
            .labelRow(top: Theme.Spacing.lg)

            if logs.isEmpty {
                VStack(spacing: Theme.Spacing.lg) {
                    LabelRule(weight: Theme.Rule.heavy)
                    EmptyDay(
                        title: isToday ? "Nothing logged yet" : "Nothing logged this day",
                        message: isToday
                            ? "Add your \(Meal.forTime().label.lowercased()) and the rings start moving."
                            : "Forgot a meal? Add it here and the day's total updates."
                    )
                }
                .labelRow(top: Theme.Spacing.lg, bottom: Theme.Spacing.lg)
            } else {
                LabelRule(weight: Theme.Rule.heavy)
                    .labelRow(top: Theme.Spacing.lg)
                let byMeal = logsByMeal
                ForEach(Meal.allCases) { meal in
                    let mealLogs = byMeal[meal] ?? []
                    MealHeader(meal: meal, calories: mealLogs.reduce(0) { $0 + $1.calories }, hasLogs: !mealLogs.isEmpty) {
                        open(meal)
                    }
                    .labelRow(top: Theme.Spacing.md)

                    if mealLogs.isEmpty {
                        EmptyMealRow(meal: meal) { open(meal) }
                            .labelRow()
                    } else {
                        ForEach(mealLogs) { log in
                            LogRow(log: log)
                                .labelRow()
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button("Delete", systemImage: "trash", role: .destructive) { delete(log) }
                                }
                        }
                    }
                }
                Color.clear
                    .frame(height: Theme.Spacing.lg)
                    .labelRow()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.paper)
        .environment(\.defaultMinListRowHeight, 1)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: isToday ? "Log food" : "Log food for this day") { open(Meal.forTime()) }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.paper)
        }
        .sheet(item: $request, onDismiss: catchUp) { request in
            LogFoodSheet(request: request)
        }
        .onAppear { shown = totals }
        .onChange(of: totals) { _, new in
            if !isLogging { shown = new }
        }
        .sensoryFeedback(trigger: displayed.entries) { old, new in
            new > old ? .success : (new < old ? .impact(weight: .medium) : nil)
        }
        .noticeAlert($notice)
    }

    private func open(_ meal: Meal) {
        isLogging = true
        request = LogRequest(day: day, meal: meal)
    }

    private func catchUp() {
        isLogging = false
        shown = totals
    }

    private func delete(_ log: FoodLog) {
        context.delete(log)
        do {
            try context.save()
        } catch {
            notice = Notice(title: "Could not delete", message: "The food is still in your log. Try again.")
        }
    }
}
