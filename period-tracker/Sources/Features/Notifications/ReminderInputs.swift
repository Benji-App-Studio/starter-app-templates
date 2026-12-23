import Foundation

/// Everything the reminders depend on. When it changes, `MainView` reschedules them.
struct ReminderInputs: Equatable {
    let days: [Date]
    let periodLength: Int
    let cycleLength: Int
    let settings: Reminders.Settings
}
