import Foundation

/// Sessions that ended on one local day, newest first.
struct DaySection: Identifiable {
    let day: Date
    let sessions: [FocusSession]
    var id: Date { day }
    var minutes: Int { sessions.reduce(0) { $0 + $1.minutes } }

    /// Groups sessions (already sorted newest first) by the day they ended.
    static func group(_ sessions: [FocusSession], calendar: Calendar = .current) -> [DaySection] {
        var sections: [DaySection] = []
        for session in sessions {
            let day = calendar.startOfDay(for: session.endedAt)
            if let last = sections.last, last.day == day {
                sections[sections.count - 1] = DaySection(day: day, sessions: last.sessions + [session])
            } else {
                sections.append(DaySection(day: day, sessions: [session]))
            }
        }
        return sections
    }
}
