import SwiftData
import SwiftUI

/// The diary. The streak and calorie summary sit on a tint (grey on a day with nothing logged); a
/// white sheet slides over it with the day switcher pinned on top, then the offer while it lasts,
/// the four meals, Berry's seed, fasting, activities and water.
struct JournalView: View {
    @Environment(AppModel.self) private var model
    @State private var day = DayKey.today
    @State private var sheet: JournalSheet?
    @Query private var allLogs: [FoodLog]

    var body: some View {
        let streak = Streak.count(days: Set(allLogs.map(\.day)))
        let tint = allLogs.contains { $0.day == day } ? Theme.blush : Theme.card
        ScrollView {
            JournalDay(day: $day, streak: streak, tint: tint, sheet: $sheet)
        }
        .background(alignment: .top) { tint.frame(height: 360).ignoresSafeArea() }
        .background(Theme.paper.ignoresSafeArea())
        .animation(Motion.screen, value: tint)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case let .addFood(meal): AddFoodSheet(meal: meal, day: day)
            case let .editLog(log): LogEditSheet(log: log)
            case .activity: ActivitySheet(day: day)
            case .fasting: FastingSheet().presentationDetents([.large])
            case .diary: DiarySettingsSheet()
            case .offer: UpsellSheet()
            }
        }
        .onAppear {
            if let meal = model.pendingMeal {
                model.pendingMeal = nil
                sheet = .addFood(meal)
            }
        }
    }
}
