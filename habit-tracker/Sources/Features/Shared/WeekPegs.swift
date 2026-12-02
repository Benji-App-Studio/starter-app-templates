import SwiftUI

/// This week on a habit key, Monday first: a peg for each day it was done, an open hole for a due
/// day missed or still to come, a pinhole where it is not due. VoiceOver hears the same as a count
/// on the key's own label, so this drawing is hidden.
struct WeekPegs: View {
    let record: HabitRecord
    let today: Date
    var onAccent = false

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(PegState.weekDays(around: today), id: \.self) { date in
                Peg(state: PegState.of(record, on: date, today: today), onAccent: onAccent)
                    .frame(width: Theme.Size.keyPeg, height: Theme.Size.keyPeg)
            }
        }
        .accessibilityHidden(true)
    }

    /// "2 of 4 due days done this week", for the key's VoiceOver label.
    static func summary(_ record: HabitRecord, today: Date) -> String? {
        let days = PegState.weekDays(around: today).filter { DayMath.daysBetween($0, today) >= 0 }
        let due = days.count { StreakMath.isScheduled(record, on: $0) }
        guard due > 0 else { return nil }
        let done = days.count { StreakMath.isDone(record, on: $0) }
        return "\(done) of \(due) due days done this week"
    }
}
