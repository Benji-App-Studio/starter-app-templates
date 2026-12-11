import Foundation

/// The three goals on the Goals tab.
enum GoalKind: String, CaseIterable, Identifiable {
    case daily, monthly, yearly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .daily: "Daily Goal"
        case .monthly: "Monthly Goal"
        case .yearly: "Yearly Goal"
        }
    }

    /// The window the goal is counted over: today, or the month or year (from the day the goals
    /// were set) that contains today.
    func interval(start: Date, calendar: Calendar = .current) -> DateInterval {
        let today = calendar.startOfDay(for: .now)
        switch self {
        case .daily:
            return DateInterval(start: today, end: calendar.date(byAdding: .day, value: 1, to: today) ?? today)
        case .monthly, .yearly:
            let unit: Calendar.Component = self == .monthly ? .month : .year
            var from = calendar.startOfDay(for: start)
            if from > today { from = today }
            while let next = calendar.date(byAdding: unit, value: 1, to: from), next <= today {
                from = next
            }
            return DateInterval(start: from, end: calendar.date(byAdding: unit, value: 1, to: from) ?? from)
        }
    }
}
