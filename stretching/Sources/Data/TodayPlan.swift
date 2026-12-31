import Foundation

/// The one class Home offers now: the next day of your program, or the free stretch of the day.
struct TodayPlan {
    let item: StretchClass
    var program: StretchProgram?
    var day: Int?
    /// True when you did a class today already.
    let hasStretched: Bool

    init?(program: StretchProgram?, sessions: [ClassSession], now: Date, calendar: Calendar = .current) {
        let today = sessions.filter { calendar.isDate($0.startedAt, inSameDayAs: now) }
        hasStretched = !today.isEmpty
        if let program, !today.contains(where: { $0.programID == program.id }),
           let next = program.nextDay(after: StretchStats(sessions: sessions).completedDays(of: program.id)),
           let item = next.stretchClass {
            self.item = item
            self.program = program
            day = next.number
            return
        }
        let done = Set(today.map(\.classID))
        guard let item = Catalog.dailyStretch(on: now, skipping: done) else { return nil }
        self.item = item
    }
}
