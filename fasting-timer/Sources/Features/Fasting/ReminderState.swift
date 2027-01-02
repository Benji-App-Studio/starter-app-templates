import Foundation

/// Which reminders are on, and when. The planned notifications follow this value.
struct ReminderState: Hashable {
    let atGoal: Bool
    let atStart: Bool
    let startHour: Int
    let startMinute: Int
    /// The length of the next candle.
    let hours: Int
}
