import Foundation

/// The words of the reminders. The quiet ones can be read by anybody who looks at the phone.
enum ReminderConfig {
    static let quiet = (title: AppConfig.name, body: "A small note from your flower.")

    static func period(days: Int, isQuiet: Bool) -> (title: String, body: String) {
        if isQuiet { return quiet }
        return (days == 0 ? "Your period can start today" : days == 1 ? "Your period can start tomorrow" : "Your period can start in \(days.days)", "Is everything with you that you need?")
    }
    static func fertile(isQuiet: Bool) -> (title: String, body: String) {
        isQuiet ? quiet : ("Your fertile days likely start today", "This is an estimate from your own cycles.")
    }
    static func daily(isQuiet: Bool) -> (title: String, body: String) {
        isQuiet ? quiet : ("How was today?", "One tap and it is written down.")
    }

    static let deniedTitle = "Notifications are off"
    static let deniedMessage = "Allow them for \(AppConfig.name) in the Settings app. Then turn the reminder on here."
}
