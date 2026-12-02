import SwiftData
import SwiftUI

/// The week at a glance, Monday to Sunday: a tiny ring per day, today marked, future days quiet.
/// Past days open their detail.
struct WeekStrip: View {
    let today: Int
    let target: Int
    let onSelect: (Int) -> Void

    @Query private var logs: [FoodLog]

    init(today: Int, target: Int, onSelect: @escaping (Int) -> Void) {
        self.today = today
        self.target = target
        self.onSelect = onSelect
        let monday = DayKey.week(of: today)[0]
        _logs = Query(filter: #Predicate<FoodLog> { $0.day >= monday })
    }

    private var caloriesByDay: [Int: Int] {
        logs.reduce(into: [:]) { sums, log in sums[log.day, default: 0] += log.calories }
    }

    var body: some View {
        let calories = caloriesByDay
        // No gaps: each day's hit area runs edge to edge so it stays near 44 pt on small screens.
        HStack(spacing: 0) {
            ForEach(DayKey.week(of: today), id: \.self) { day in
                WeekDayCell(
                    day: day,
                    calories: calories[day] ?? 0,
                    target: target,
                    isToday: day == today,
                    isFuture: day > today
                ) {
                    if day < today { onSelect(day) }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("This week")
    }
}
