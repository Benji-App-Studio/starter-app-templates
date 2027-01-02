import Foundation

extension PlannerTask {
    /// True when the task hangs on planning day `date`.
    func occurs(on date: Date) -> Bool {
        guard let day else { return false }
        // Single things are the most by far, and their key answers without the calendar.
        if repeatRule == .once, !dayKey.isEmpty { return dayKey == PlanDay.key(date) }
        let target = PlanDay.start(date)
        let first = PlanDay.start(day)
        guard repeatRule != .once else { return target == first }
        guard target >= first else { return false }
        let key = PlanDay.key(target)
        if skippedKeys.contains(key) { return false }
        if let lastKey, key > lastKey { return false }
        let calendar = PlanDay.calendar
        switch repeatRule {
        case .once, .daily:
            return true
        case .weekly:
            return calendar.component(.weekday, from: target) == calendar.component(.weekday, from: first)
        case .monthly:
            // The 31st comes on the last day of a shorter month.
            let wanted = monthDay ?? calendar.component(.day, from: first)
            let length = calendar.range(of: .day, in: .month, for: target)?.count ?? 31
            return calendar.component(.day, from: target) == min(wanted, length)
        }
    }

    /// A thing in the basket has one completion, kept under the "inbox" key.
    func isDone(on date: Date?) -> Bool {
        completedKeys.contains(completionKey(date))
    }

    func setDone(_ done: Bool, on date: Date?) {
        let key = completionKey(date)
        completedKeys.removeAll { $0 == key }
        if done { completedKeys.append(key) }
    }

    /// Done or not in the basket. The day it was done stands behind the "inbox" key, for the shelf.
    func setDoneInBasket(_ done: Bool, today: Date) {
        if let index = completedKeys.firstIndex(of: "inbox") {
            completedKeys.removeSubrange(index..<min(index + 2, completedKeys.count))
        }
        if done { completedKeys += ["inbox", PlanDay.key(today)] }
    }

    /// Moves the task to a day, or into the basket with nil. "Done" belongs to the old day and goes;
    /// the days from the time when it was a repeat stay on the shelf.
    func setDay(_ date: Date?) {
        let next = date.map(PlanDay.start)
        if next != day.map(PlanDay.start), repeatRule == .once {
            if let day { setDone(false, on: day) } else { setDoneInBasket(false, today: .now) }
        }
        day = next
        dayKey = next.map(PlanDay.key) ?? ""
    }

    // MARK: Repeats

    /// Takes one day out of a repeat, with what was done and ticked on it.
    func skip(_ date: Date) {
        let key = PlanDay.key(date)
        setDone(false, on: date)
        ticks[key] = nil
        if !skippedKeys.contains(key) { skippedKeys.append(key) }
    }

    /// Ends this repeat on the day before `date`. Everything from then on belongs to `next`.
    func handOver(to next: PlannerTask, from date: Date) {
        let key = PlanDay.key(date)
        next.completedKeys = completedKeys.filter { $0 >= key }
        next.ticks = ticks.filter { $0.key >= key }
        if next.repeatRule != .once {
            next.skippedKeys = skippedKeys.filter { $0 >= key }
            next.lastKey = lastKey
        }
        completedKeys.removeAll { $0 >= key }
        skippedKeys.removeAll { $0 >= key }
        ticks = ticks.filter { $0.key < key }
        lastKey = PlanDay.key(PlanDay.adding(-1, to: date))
    }

    /// A weekly or monthly repeat went to another day: the days that were taken out and the end go along.
    func moveGaps(by days: Int) {
        func moved(_ key: String) -> String {
            PlanDay.date(key: key).map { PlanDay.key(PlanDay.adding(days, to: $0)) } ?? key
        }
        if days != 0, repeatRule == .weekly || repeatRule == .monthly {
            skippedKeys = skippedKeys.map(moved)
            lastKey = lastKey.map(moved)
        }
        // The day somebody just chose always counts.
        if let last = lastKey, last < dayKey { lastKey = dayKey }
    }

    private func completionKey(_ date: Date?) -> String {
        guard day != nil, let date else { return "inbox" }
        return PlanDay.key(date)
    }

    // MARK: Checklist

    /// The checklist as it stands on `date`. A repeating task starts each day with a clean list.
    func checklist(on date: Date?) -> [Subtask] {
        guard repeatRule != .once, let date else { return subtasks }
        let ticked = Set(ticks[PlanDay.key(date)] ?? [])
        return subtasks.map { Subtask(id: $0.id, title: $0.title, isDone: ticked.contains($0.id)) }
    }

    func toggleStep(_ id: UUID, on date: Date?) {
        if repeatRule != .once, let date {
            var all = ticks
            var day = all[PlanDay.key(date)] ?? []
            if day.contains(id) { day.removeAll { $0 == id } } else { day.append(id) }
            all[PlanDay.key(date)] = day.isEmpty ? nil : day
            ticks = all
        } else {
            var list = subtasks
            guard let index = list.firstIndex(where: { $0.id == id }) else { return }
            list[index].isDone.toggle()
            subtasks = list
        }
    }

    /// A single copy of a repeating task for one day, so that day can change on its own.
    func copy(for date: Date) -> PlannerTask {
        let copy = PlannerTask(title: title, symbol: symbol, color: color, day: PlanDay.start(date),
                               startMinute: startMinute, duration: duration)
        copy.alerts = alerts
        copy.subtasks = checklist(on: date)
        copy.notes = notes
        return copy
    }
}
