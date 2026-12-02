import Foundation

/// Whether reminders are on and when they fire: the scheduled notifications follow this value.
struct ReminderState: Hashable {
    let enabled: Bool
    let schedule: ReminderSchedule
}
