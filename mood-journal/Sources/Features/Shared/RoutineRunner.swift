import SwiftData
import SwiftUI

/// What tapping a routine task does: open its screen, or tick it off when it is a simple check.
enum RoutineRunner {
    /// Returns the sheet to show, or nil when the tap was handled in place.
    static func run(_ entry: RoutineEntry, on day: Date, model: AppModel, context: ModelContext,
                    toasts: ToastCenter) -> ActivitySheet? {
        let source = ActivitySheet.row(entry.task)
        switch entry.task.action {
        case .mood: return ActivitySheet(page: .newMood(day: day, level: nil), source: source)
        case .gratitude, .anxiety, .worry:
            return entry.task.action.journalKind.map { ActivitySheet(page: .newJournal($0, day: day), source: source) }
        case .breathing:
            return ActivitySheet(page: .breathing(entry.task, day: day), source: source)
        case .test:
            model.tab = .tests
            return nil
        case .check:
            if entry.isDone {
                RoutineLogger.clear(entry.task, on: day, in: context)
            } else {
                RoutineLogger.checkOff(entry.task, on: day, in: context)
                if entry.done + 1 >= entry.task.timesPerDay { toasts.show("Routine updated") }
                if DayMath.isSameDay(day, .now) { model.recordActivity() }
            }
            return nil
        }
    }
}
