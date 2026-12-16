import Foundation

/// The routine for one day. Journaling, mood and test tasks count the real entries made that day,
/// so finishing a mood card ticks "Track Your Mood" wherever it was started. Breathing and simple
/// check-off tasks count their `RoutineLog`.
struct RoutineDay {
    let day: Date
    let entries: [RoutineEntry]

    var left: Int { entries.filter { !$0.isSettled }.count }

    /// How much of the day is done, 0...1, for the week strip's rings.
    var progress: Double {
        entries.isEmpty ? 0 : Double(entries.filter(\.isDone).count) / Double(entries.count)
    }

    init(day: Date, tasks: [RoutineTask], logs: [RoutineLog], checkIns: [CheckIn],
         journals: [JournalEntry], records: [TestRecord]) {
        self.day = DayMath.start(day)
        let sameDay = { (date: Date) in DayMath.isSameDay(date, day) }
        let dayLogs = logs.filter { sameDay($0.day) }
        let moods = checkIns.filter { sameDay($0.date) }.count
        let tests = records.filter { $0.completedAt.map(sameDay) ?? false }.count
        entries = tasks
            .filter { $0.isScheduled(on: day) }
            .map { task in
                let log = dayLogs.first { $0.taskID == task.id }
                let counted: Int = switch task.action {
                case .mood: moods
                case .test: tests
                case .gratitude, .anxiety, .worry:
                    journals.filter { sameDay($0.date) && $0.kind == task.action.journalKind }.count
                case .breathing, .check: log?.count ?? 0
                }
                return RoutineEntry(task: task, done: min(counted, task.timesPerDay), skipped: log?.skipped ?? false)
            }
            // Pending first (newest on top), then skipped, then done, as the reference app orders them.
            .sorted { a, b in
                let rank = { (e: RoutineEntry) in e.isDone ? 2 : e.skipped ? 1 : 0 }
                return rank(a) != rank(b) ? rank(a) < rank(b) : a.task.createdAt > b.task.createdAt
            }
    }
}
