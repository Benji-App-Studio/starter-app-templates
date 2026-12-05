import Foundation

extension PlannerTask {
    /// True when the task shows on planning day `date`.
    func occurs(on date: Date) -> Bool {
        guard let day else { return false }
        let target = PlanDay.start(date)
        let anchor = PlanDay.start(day)
        if target < anchor { return false }
        let calendar = PlanDay.calendar
        switch repeatRule {
        case .once:
            return target == anchor
        case .daily:
            return true
        case .weekly:
            return calendar.component(.weekday, from: target) == calendar.component(.weekday, from: anchor)
        case .monthly:
            return calendar.component(.day, from: target) == calendar.component(.day, from: anchor)
        }
    }

    /// Inbox tasks have one completion, kept under the "inbox" key.
    func isDone(on date: Date?) -> Bool {
        completedKeys.contains(completionKey(date))
    }

    func setDone(_ done: Bool, on date: Date?) {
        let key = completionKey(date)
        completedKeys.removeAll { $0 == key }
        if done { completedKeys.append(key) }
    }

    private func completionKey(_ date: Date?) -> String {
        guard day != nil, let date else { return "inbox" }
        return PlanDay.key(date)
    }

    /// A copy for "Duplicate": same details, not completed.
    func duplicate() -> PlannerTask {
        let copy = PlannerTask(title: title, symbol: symbol, color: color, day: day,
                               startMinute: startMinute, duration: duration)
        copy.repeatRule = repeatRule
        copy.alerts = alerts
        copy.subtasks = subtasks.map { Subtask(title: $0.title) }
        copy.notes = notes
        return copy
    }
}
