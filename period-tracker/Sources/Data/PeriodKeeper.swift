import SwiftData

/// Starting and ending a period. While one runs, its days are marked as they come, up to the usual length; then the app asks.
enum PeriodKeeper {
    static func start(on day: Day, _ diary: Diary, model: AppModel, in context: ModelContext) {
        DayLogs.markPeriod([day], in: context)
        model.runningStart = day
    }

    static func undoStart(_ day: Day, model: AppModel, in context: ModelContext) {
        DayLogs.clearPeriod([day], in: context)
        model.runningStart = nil
    }

    static func stillOn(_ diary: Diary, model: AppModel, in context: ModelContext) {
        guard let current = diary.book.current else { return }
        DayLogs.markPeriod(current.start...diary.today, in: context)
        model.runningStart = current.start
    }

    /// `last` was the last day with bleeding.
    static func end(on last: Day, _ diary: Diary, model: AppModel, in context: ModelContext) {
        model.runningStart = nil
        guard let current = diary.book.current, last >= current.start else { return }
        DayLogs.markPeriod(current.start...last, in: context)
        if last < diary.today { DayLogs.clearPeriod((last + 1)...diary.today, in: context) }
    }

    /// Marks the days that have come since the app was open last.
    static func fill(_ diary: Diary, model: AppModel, in context: ModelContext) {
        guard let start = model.runningStart else { return }
        let book = diary.book
        guard let current = book.current, current.start == start, book.today - current.periodEnd <= 14, !book.input.isPregnant else {
            model.runningStart = nil
            return
        }
        let last = min(book.today, start + book.averagePeriod - 1)
        let missing = last > current.periodEnd ? (current.periodEnd + 1)...last : nil
        if let missing { DayLogs.markPeriod(missing, in: context) }
    }

    /// After the days were marked by hand.
    static func follow(_ days: Set<Day>, _ diary: Diary, model: AppModel, in context: ModelContext) {
        DayLogs.setPeriodDays(days, in: context)
        let book = CycleBook(model.cycleInput(periodDays: Array(days), today: diary.today))
        model.runningStart = book.isOnPeriod ? book.current?.start : nil
    }
}
