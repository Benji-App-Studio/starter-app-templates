import SwiftData
import SwiftUI

/// Everything on the Journal that belongs to one day, with queries filtered to it.
struct JournalDay: View {
    let day: Int
    let streak: Int
    @Binding var sheet: JournalSheet?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var logs: [FoodLog]
    @Query private var activities: [ActivityLog]
    @Query private var water: [WaterLog]

    init(day: Int, streak: Int, sheet: Binding<JournalSheet?>) {
        self.day = day
        self.streak = streak
        _sheet = sheet
        _logs = Query(filter: #Predicate<FoodLog> { $0.day == day }, sort: \.createdAt)
        _activities = Query(filter: #Predicate<ActivityLog> { $0.day == day }, sort: \.createdAt)
        _water = Query(filter: #Predicate<WaterLog> { $0.day == day })
    }

    /// [day, items logged]: a light tap when something is added to the day on screen, not on a day switch.
    private var logged: [Int] { [day, logs.count + activities.count] }

    private func addedFeedback(_ old: [Int], _ new: [Int]) -> SensoryFeedback? {
        old[0] == new[0] && new[1] > old[1] ? .impact(weight: .light) : nil
    }

    var body: some View {
        let burned = activities.reduce(0) { $0 + $1.calories }
        VStack(spacing: Theme.Spacing.md) {
            CalorieSummary(totals: Totals(logs), burned: burned, target: model.dailyTarget, macroGoals: model.macroTargets)
            if !model.entitled {
                OfferCard { sheet = .offer }
            }
            ForEach(Meal.allCases) { meal in
                MealCard(meal: meal, logs: logs.filter { $0.meal == meal }, target: model.dailyTarget,
                         onAdd: { sheet = .addFood(meal) }, onEdit: { sheet = .editLog($0) },
                         onDelete: { context.delete($0) })
            }
            if day == DayKey.today {
                SeedCard(streak: streak, loggedFood: !logs.isEmpty,
                         drankWater: (water.first?.glasses ?? 0) > 0, moved: !activities.isEmpty)
            }
            if model.fastingEnabled {
                FastingCard { sheet = .fasting }
            }
            ActivitiesCard(logs: activities, onAdd: { sheet = .activity }, onDelete: { context.delete($0) })
            WaterCard(day: day, goal: model.waterGoal) { sheet = .diary }
            Button("Customize my diary") { sheet = .diary }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .buttonStyle(PillButtonStyle(fill: .clear, outline: Theme.hairline, horizontalPadding: Theme.Spacing.lg))
        }
        .sensoryFeedback(trigger: logged, addedFeedback)
    }
}
