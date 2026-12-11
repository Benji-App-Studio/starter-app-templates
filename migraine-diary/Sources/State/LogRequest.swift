import Foundation

/// Opens the log flow: a new record, or an existing one at a given step.
struct LogRequest: Identifiable, Hashable {
    let id = UUID()
    /// Nil for a new record.
    var attackID: UUID?
    var step: LogStep?
    /// Open straight to the summary (tapping a saved record).
    var showSummary = false
    /// A start time for a new record, e.g. a day picked on the calendar.
    var start: Date?
}
