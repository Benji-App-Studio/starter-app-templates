import Foundation

/// Asks for a few words about a day that was just done.
struct MemoAsk: Identifiable {
    let habit: Habit
    let day: Day

    var id: String { "\(habit.id.uuidString)-\(day.number)" }
}
