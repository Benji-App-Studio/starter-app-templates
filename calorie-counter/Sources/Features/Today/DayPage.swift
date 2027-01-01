import SwiftData
import SwiftUI

/// One day: the plate on its cloth, then the next meal, the other meals, the macros and the extras.
struct DayPage: View {
    let day: Int
    let today: Int
    let plateHeight: CGFloat
    let isHeld: Bool
    let onDay: (Int) -> Void
    let onAdd: (Meal) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var weekLogs: [FoodLog]
    @Query private var activities: [ActivityLog]
    @Query private var waters: [WaterLog]
    @State private var goesForward = true
    @State private var loggedDays: Set<Int> = []
    @State private var again: [Meal: [Repeat]] = [:]
    @State private var editing: FoodLog?
    @State private var customizes = false
    @State private var hasArrived = false

    init(day: Int, today: Int, plateHeight: CGFloat, isHeld: Bool, onDay: @escaping (Int) -> Void, onAdd: @escaping (Meal) -> Void) {
        self.day = day
        self.today = today
        self.plateHeight = plateHeight
        self.isHeld = isHeld
        self.onDay = onDay
        self.onAdd = onAdd
        let week = DayKey.week(of: day)
        let first = week[0], last = week[6]
        _weekLogs = Query(filter: #Predicate { $0.day >= first && $0.day <= last }, sort: \.createdAt)
        _activities = Query(filter: #Predicate { $0.day == day }, sort: \.createdAt)
        _waters = Query(filter: #Predicate { $0.day == day })
    }

    private var logs: [FoodLog] { weekLogs.filter { $0.day == day } }
    private var burned: Int { model.showsActivity ? activities.reduce(0) { $0 + $1.calories } : 0 }
    private var isFasting: Bool { model.fastingEnabled && model.fastStart != nil && day == today }

    var body: some View {
        let logs = logs
        let totals = Totals(logs)
        ScrollView {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    DayTop(day: day, today: today, streak: Streak.count(days: loggedDays, today: today), week: week, onDay: go)
                    DayPlate(day: day, eaten: totals.calories, goal: model.dailyTarget, burned: burned, height: plateHeight, mix: model.sprinkles,
                             isCovered: isFasting, isHeld: isHeld || editing != nil, goesForward: goesForward, onTurn: turn)
                }
                .padding(.bottom, KitchenScene.foot)
                // Longer than the page, so pulling down shows more cloth and not its end.
                .background { TableCloth().padding(.top, -700) }
                .zIndex(1)
                ZStack(alignment: .top) {
                    VStack(spacing: Theme.Spacing.sm) {
                        meals(logs)
                        MacroCard(totals: totals, goals: model.macroTargets, saltFirst: model.answers.care.hasHighBloodPressure)
                        extras
                        if day == today { PlantCard(streak: Streak.count(days: loggedDays, today: today)) }
                        Button("Change this page") { customizes = true }
                            .font(Theme.Typeface.calloutStrong)
                            .foregroundStyle(Theme.body)
                            .frame(minHeight: Theme.Size.target)
                    }
                    // The cards of a day belong to its plate and travel with it.
                    .id(day)
                    .transition(Motion.pass(forward: goesForward, reduceMotion: reduceMotion))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .geometryGroup()
                .offset(y: hasArrived || reduceMotion ? 0 : 90)
                .opacity(hasArrived ? 1 : 0)
            }
            .animation(Motion.reduced(Motion.step, reduceMotion), value: logs.count)
        }
        .scrollIndicators(.hidden)
        .tabPage(coverAfter: DayTop.height + plateHeight + KitchenScene.foot)
        .sheet(item: $editing) { LogSheet(log: $0) }
        .sheet(isPresented: $customizes) { CustomizeSheet() }
        .onAppear { withAnimation(Motion.reduced(Motion.table, reduceMotion)) { hasArrived = true } }
        .task(id: LoadKey(day: day, count: weekLogs.count)) { load() }
    }

    private struct LoadKey: Equatable {
        let day: Int
        let count: Int
    }

    private var week: [(day: Int, eaten: Double)] {
        let sums = Dictionary(weekLogs.map { ($0.day, $0.calories) }, uniquingKeysWith: +)
        return DayKey.week(of: day).map { ($0, Double(sums[$0] ?? 0) / Double(model.dailyTarget)) }
    }

    private func load() {
        loggedDays = Streak.loggedDays(in: context)
        again = Repeat.latest(before: day, in: context)
    }

    private func go(_ next: Int) {
        guard next != day, next <= today else { return }
        goesForward = next > day
        withAnimation(Motion.reduced(Motion.slide, reduceMotion)) { onDay(next) }
    }

    private func turn(_ days: Int) { go(DayKey.shift(day, by: days)) }

    // MARK: Meals

    /// The next meal without food stands first, today only. The others keep the order of the day.
    private func meals(_ logs: [FoodLog]) -> some View {
        let byMeal = Dictionary(grouping: logs, by: \.meal)
        let now = Meal.coming(at: .now)
        let coming = Meal.allCases.drop { $0 != now }.first { byMeal[$0] == nil }
        let next = day == today ? coming : nil
        let order = next.map { first in [first] + Meal.allCases.filter { $0 != first } } ?? Meal.allCases
        return ForEach(order.map { Place(meal: $0, isNext: $0 == next) }) { place in
            let meal = place.meal
            MealCard(
                meal: meal, logs: byMeal[meal] ?? [], budget: meal.budget(of: model.dailyTarget, snacks: model.answers.snacks),
                isNext: place.isNext, again: byMeal[meal] == nil ? again[meal] ?? [] : [],
                onAdd: { onAdd(meal) }, onAgain: { log(again[meal] ?? [], for: meal) }, onOpen: { editing = $0 }
            )
            .transition(place.isNext ? Motion.pass(forward: true, reduceMotion: reduceMotion) : Motion.row(reduceMotion: reduceMotion))
        }
    }

    /// The next meal is a card of its own: when it is logged it leaves, and the one after it comes in.
    private struct Place: Identifiable {
        let meal: Meal
        let isNext: Bool
        var id: String { isNext ? "next-\(meal.rawValue)" : meal.rawValue }
    }

    private func log(_ repeats: [Repeat], for meal: Meal) {
        for (index, item) in repeats.enumerated() {
            context.insert(FoodLog(day: day, meal: meal, food: item.food, servings: item.servings, createdAt: .now.addingTimeInterval(Double(index) / 100)))
        }
        try? context.save()
    }

    // MARK: Water, moving, fasting

    @ViewBuilder private var extras: some View {
        if model.fastingEnabled, day == today { FastingCard() }
        if model.showsWater || model.showsActivity {
            TileRow {
                if model.showsWater { WaterTile(day: day, log: waters.first, goal: model.waterGoal) }
                if model.showsActivity { ActivityTile(day: day, activities: activities) }
            }
        }
    }
}
