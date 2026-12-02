import SwiftUI

/// The last seven days as dots: filled when done, hollow when missed, a faint socket when not due.
struct WeekDots: View {
    let record: HabitRecord
    let today: Date

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(0..<7, id: \.self) { index in
                let date = DayMath.addDays(today, index - 6)
                let scheduled = StreakMath.isScheduled(record, on: date)
                let done = StreakMath.isDone(record, on: date)
                Circle()
                    .fill(done ? Theme.accent : scheduled ? .clear : Theme.track)
                    .strokeBorder(done ? Theme.accent : scheduled ? Theme.muted : .clear, lineWidth: Theme.Line.mark)
                    .frame(width: Theme.Size.weekDot, height: Theme.Size.weekDot)
            }
        }
        .accessibilityHidden(true)
    }
}
