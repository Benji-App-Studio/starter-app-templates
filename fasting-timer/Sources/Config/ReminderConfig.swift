import Foundation

/// The words of the two reminders. Nothing else is ever sent.
enum ReminderConfig {
    static let startTitle = "The kitchen closes now"
    static func startBody(hours: Int, end: String) -> String { "Light your \(hours)-hour candle, and it is out at \(end)." }
    static let goalTitle = "Your candle burned down"
    static func goalBody(hours: Int) -> String { "\(hours) hours. The kitchen is open when you are ready." }
    static let lightAction = "Light it"
    static let endAction = "End the fast"
    static let deniedTitle = "Notifications are off"
    static let deniedMessage = "\(AppConfig.name) may not send notifications. You can allow them in the Settings app."
}
