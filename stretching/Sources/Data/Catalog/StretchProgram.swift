import Foundation

/// A day-by-day program: one class a day, in order. Progress is the set of days finished.
struct StretchProgram: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let summary: String
    let art: String
    let focus: BodyArea
    /// The class ids, one per day, in order.
    let classIDs: [String]
    var isFree = false
    /// The month-long challenge shown at the top of Home and Programs.
    var isChallenge = false

    var days: [ProgramDay] {
        classIDs.enumerated().map { ProgramDay(number: $0.offset + 1, classID: $0.element) }
    }

    var dayCount: Int { classIDs.count }

    /// The first day that is still open, or nil when the program is done.
    func nextDay(after completed: Set<Int>) -> ProgramDay? {
        days.first { !completed.contains($0.number) }
    }

    /// The typical class length at a level, for the program card.
    func averageMinutes(at level: Level) -> Int {
        let minutes = days.compactMap { $0.stretchClass?.minutes(at: level) }
        guard !minutes.isEmpty else { return 0 }
        return Int((Double(minutes.reduce(0, +)) / Double(minutes.count)).rounded())
    }
}
