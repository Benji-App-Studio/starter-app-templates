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

    /// The typical class length, for the program card.
    var averageMinutes: Int {
        let minutes = days.compactMap { $0.stretchClass?.minutes }
        guard !minutes.isEmpty else { return 0 }
        return Int((Double(minutes.reduce(0, +)) / Double(minutes.count)).rounded())
    }
}
