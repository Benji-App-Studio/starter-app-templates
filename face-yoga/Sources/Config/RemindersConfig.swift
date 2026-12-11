import Foundation

/// Copy and defaults for the training reminder.
enum RemindersConfig {
    /// `Calendar` weekday numbers, 1 = Sunday. Default: Monday, Wednesday, Friday.
    static let defaultDays = [2, 4, 6]
    /// 8:00 in the evening.
    static let defaultMinutes = 20 * 60
    static let title = "Time for your face yoga"
    static let body = "A few calm minutes is all it takes. Your routine is ready."
    static let encouragement = "A regular time makes the habit easy to keep."
    static let offNote = "Notifications are off for this app. Turn them on in Settings to get your reminder."
}
