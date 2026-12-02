import Foundation

/// What one day of one habit looks like as a peg on the board.
enum PegState: Equatable {
    /// Checked off: a peg sits in the hole.
    case done
    /// Due and gone by without a check-off: an empty hole.
    case missed
    /// Due today and not done yet.
    case pending
    /// Due on a day still to come.
    case upcoming
    /// Not due that day (or before the habit existed): a pinhole.
    case off

    static func of(_ record: HabitRecord, on date: Date, today: Date) -> PegState {
        guard StreakMath.isScheduled(record, on: date) else { return .off }
        if StreakMath.isDone(record, on: date) { return .done }
        let offset = DayMath.daysBetween(today, date)
        if offset > 0 { return .upcoming }
        return offset == 0 ? .pending : .missed
    }

    /// The days of the week containing `today`, Monday first, plus `extraWeeks` full weeks before it.
    static func weekDays(around today: Date, extraWeeks: Int = 0) -> [Date] {
        let start = DayMath.addDays(DayMath.monday(of: today), -extraWeeks * 7)
        return (0..<(7 * (extraWeeks + 1))).map { DayMath.addDays(start, $0) }
    }
}
