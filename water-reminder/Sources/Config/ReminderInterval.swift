import Foundation

/// One "How often" choice in Settings.
struct ReminderInterval: Identifiable, Hashable {
    var id: Int { minutes }
    let minutes: Int
    let title: String
}
