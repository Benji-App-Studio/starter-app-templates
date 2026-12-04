import Foundation
import SwiftData

/// A task in the daily routine. It shows on the days in `activeDays`, from `startDate` on.
@Model
final class RoutineTask {
    var id: UUID = UUID()
    var title: String = ""
    /// The caption above the title, e.g. "Journaling".
    var category: String = ""
    /// `RoutineAction` raw value: what tapping the task opens.
    var actionRaw: String = RoutineAction.check.rawValue
    var symbol: String = "checkmark.circle"
    var startDate: Date = Date.now
    var timesPerDay: Int = 1
    /// Calendar weekdays, 1 = Sunday … 7 = Saturday.
    var activeDays: [Int] = [1, 2, 3, 4, 5, 6, 7]
    var createdAt: Date = Date.now

    init(title: String, category: String, action: RoutineAction, symbol: String, startDate: Date = .now,
         timesPerDay: Int = 1, activeDays: [Int] = [1, 2, 3, 4, 5, 6, 7], createdAt: Date = .now) {
        self.title = title
        self.category = category
        self.actionRaw = action.rawValue
        self.symbol = symbol
        self.startDate = startDate
        self.timesPerDay = timesPerDay
        self.activeDays = activeDays
        self.createdAt = createdAt
    }

    var action: RoutineAction { RoutineAction(rawValue: actionRaw) ?? .check }

    func isScheduled(on day: Date, calendar: Calendar = .current) -> Bool {
        let start = calendar.startOfDay(for: startDate)
        guard calendar.startOfDay(for: day) >= start else { return false }
        return activeDays.contains(calendar.component(.weekday, from: day))
    }
}
