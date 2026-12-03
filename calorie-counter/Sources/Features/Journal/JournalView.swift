import SwiftData
import SwiftUI

/// The diary. A tinted header with the streak and day switcher, the calorie summary, the offer while
/// it lasts, the four meals, fasting, activities, water and Berry's seed.
struct JournalView: View {
    @Environment(AppModel.self) private var model
    @State private var day = DayKey.today
    @State private var sheet: JournalSheet?
    @Query private var allLogs: [FoodLog]

    var body: some View {
        let streak = Streak.count(days: Set(allLogs.map(\.day)))
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                JournalHeader(day: $day, streak: streak)
                JournalDay(day: day, streak: streak, sheet: $sheet)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .background(alignment: .top) { Theme.blush.frame(height: 320).ignoresSafeArea() }
        .background(Theme.paper.ignoresSafeArea())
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
