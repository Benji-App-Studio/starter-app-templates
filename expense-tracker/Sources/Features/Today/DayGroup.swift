import Foundation

/// The expenses of one day, newest first, with the day's total.
struct DayGroup: Identifiable {
    let id: Date
    let label: String
    let totalCents: Int
    let expenses: [Expense]

    /// Groups expenses that are already sorted newest first.
    static func make(from expenses: [Expense], now: Date) -> [DayGroup] {
        let calendar = Calendar.current
        var groups: [DayGroup] = []
        var current: [Expense] = []
        var currentDay: Date?

        func close() {
            guard let day = currentDay, !current.isEmpty else { return }
            groups.append(DayGroup(
                id: day,
                label: BudgetPeriod.dayLabel(for: day, now: now),
                totalCents: current.reduce(0) { $0 + $1.amountCents },
                expenses: current
            ))
        }

        for expense in expenses {
            let day = calendar.startOfDay(for: expense.spentAt)
            if day != currentDay {
                close()
                currentDay = day
                current = []
            }
            current.append(expense)
        }
        close()
        return groups
    }
}
