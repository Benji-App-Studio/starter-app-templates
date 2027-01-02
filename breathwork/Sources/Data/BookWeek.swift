import Foundation

/// One page of the book: seven days, six kinds of breath, one slot for each session.
struct BookWeek: Identifiable, Hashable {
    let start: Date
    let days: [Date]
    let holes: [BookHole]
    let minutes: Int
    let breaths: Int

    var id: Date { start }

    init(start: Date, sessions: [BreathSession], calendar: Calendar) {
        self.start = start
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
        self.days = days
        minutes = (sessions.reduce(0) { $0 + $1.seconds } + 30) / 60
        breaths = sessions.reduce(0) { $0 + $1.breaths }
        let cells = Dictionary(grouping: sessions.sorted { $0.date < $1.date }) { session in
            Cell(day: days.lastIndex { $0 <= session.date } ?? 0, kind: Catalog.category(of: session.sourceID))
        }
        holes = cells.flatMap { cell, sessions in
            let lengths = sessions.map { max(1, ($0.seconds + 30) / 60) }
            let shown = lengths.count > 3 ? [lengths.reduce(0, +)] : lengths
            return shown.enumerated().map {
                BookHole(day: cell.day, kind: cell.kind, minutes: $0.element, place: $0.offset, places: shown.count)
            }
        }
        .sorted { ($0.day, $0.place) < ($1.day, $1.place) }
    }

    private struct Cell: Hashable {
        let day: Int
        let kind: Category
    }

    /// This week first, also when it is empty, then every earlier week that has a session.
    static func pages(of sessions: [BreathSession], now: Date = .now, calendar: Calendar = .current) -> [BookWeek] {
        func start(_ date: Date) -> Date { calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date) }
        let weeks = Dictionary(grouping: sessions) { start($0.date) }
        let current = start(now)
        return [BookWeek(start: current, sessions: weeks[current] ?? [], calendar: calendar)]
            + weeks.keys.filter { $0 != current }.sorted(by: >)
            .map { BookWeek(start: $0, sessions: weeks[$0] ?? [], calendar: calendar) }
    }
}
