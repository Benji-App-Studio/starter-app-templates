import Foundation

/// A day the expense can be booked on: today, yesterday, or the day an edited expense already had.
struct DayChoice: Identifiable {
    let id: Date
    let label: String
    let date: Date

    static func choices(now: Date, existing: Date?) -> [DayChoice] {
        let calendar = Calendar.current
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        var choices = [
            DayChoice(id: calendar.startOfDay(for: now), label: "Today", date: now),
            DayChoice(id: calendar.startOfDay(for: yesterday), label: "Yesterday", date: yesterday),
        ]
        if let existing, !choices.contains(where: { $0.id == calendar.startOfDay(for: existing) }) {
            choices.append(DayChoice(
                id: calendar.startOfDay(for: existing),
                label: BudgetPeriod.dayLabel(for: existing, now: now),
                date: existing
            ))
        }
        return choices
    }
}
