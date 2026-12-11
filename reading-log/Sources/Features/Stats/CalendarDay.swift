import Foundation

/// A day picked on the calendar, with the sessions that ended on it.
struct CalendarDay: Identifiable {
    let date: Date
    let sessions: [ReadingSession]

    var id: Date { date }
}
