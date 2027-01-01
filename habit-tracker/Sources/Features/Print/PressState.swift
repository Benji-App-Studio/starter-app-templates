import Foundation

/// What is on the press for a habit on a day: which sheet, and how many days of ink it has.
struct PressState {
    let sheet: PrintSheet
    let days: Double
    /// Prints finished before this sheet.
    let finished: Int

    /// `held` is the number of prints that were finished before the last log. A sheet that is finished
    /// since then stays in its place until it goes to the wall. A day before `today` that finished a
    /// sheet shows that sheet, not the empty one after it.
    init(habit: Habit, record: HabitRecord, day: Day, today: Day, held: Int? = nil) {
        let total = InkMath.total(record, through: day)
        let held = held ?? (day < today ? InkMath.finished(InkMath.total(record, through: day + -1)) : nil)
        let finished = InkMath.finished(total)
        if let held, finished > held {
            self.finished = held
            days = Double(PrintSheet.length)
        } else {
            self.finished = finished
            days = InkMath.onPress(total)
        }
        sheet = habit.sheet(self.finished)
    }

    /// Whole days of ink, for words.
    var wholeDays: Int { Int(days + 0.002) }

    /// "7/20", on the sheet itself.
    var tag: String { "\(wholeDays)/\(PrintSheet.length)" }

    var spoken: String { "Print \(finished + 1), \(wholeDays) of \(PrintSheet.length) days" }
}
