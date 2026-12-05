import Foundation
import SwiftData

/// A local notification the parent set up: recurring (feed, nap, pump, custom) or one-time.
@Model
final class Reminder {
    var id: UUID = UUID()
    var typeRaw: String = ReminderType.feed.rawValue
    var isRecurring: Bool = true
    var isOn: Bool = true
    var profileID: UUID = UUID()
    var title: String = ""
    /// Feed and pump: remind this many minutes after the last session started.
    var intervalMinutes: Int = 180
    /// Custom recurring and fixed-time naps: minutes after midnight, every day.
    var times: [Int] = []
    /// One-time reminders.
    var date: Date?
    // Nap schedule.
    var wakeMinutes: Int = 420
    var bedMinutes: Int = 1140
    var napsPerDay: Int = 3
    var usesWakeWindows: Bool = false
    var wakeWindows: [Int] = []
    var createdAt: Date = Date.now

    init(type: ReminderType, recurring: Bool, profileID: UUID) {
        self.typeRaw = type.rawValue
        self.isRecurring = recurring
        self.profileID = profileID
    }

    var type: ReminderType { ReminderType(rawValue: typeRaw) ?? .custom }
}
