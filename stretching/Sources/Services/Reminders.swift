import Foundation
import UserNotifications

/// Local notifications only: a daily stretch reminder at the chosen time, and one reminder for each
/// scheduled class that asked for it. iOS is asked for permission only when a reminder switch is
/// first turned on, never at launch.
enum Reminders {
    private static let dailyID = "daily-stretch"
    private static let classPrefix = "class-"
    private static var center: UNUserNotificationCenter { .current() }

    static func currentPermission() async -> NotificationPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .denied: .needsSettings
        default: .notAsked
        }
    }

    /// Shows the system prompt if iOS can still ask; otherwise reports where things stand.
    static func requestPermission() async -> NotificationPermission {
        let current = await currentPermission()
        guard current == .notAsked else { return current }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        return granted ? .granted : .denied
    }

    /// Replaces the daily reminder from the current settings, or clears it when off.
    static func applyDaily(isOn: Bool, minutes: Int, programTitle: String?) async {
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        guard isOn else { return }
        let content = UNMutableNotificationContent()
        content.title = "Time to stretch"
        content.body = programTitle.map { "Today's \($0) class is ready. A few minutes is all it takes." }
            ?? "A few minutes of stretching is all it takes. Noa has a class ready."
        content.sound = .default
        var components = DateComponents()
        components.hour = minutes / 60
        components.minute = minutes % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger))
    }

    /// One reminder at the time a class was scheduled for.
    static func schedule(classID: String, id: UUID, title: String, at date: Date) async {
        guard date > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = "Your scheduled class starts now."
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: classPrefix + id.uuidString, content: content, trigger: trigger))
    }

    static func cancelClass(id: UUID) {
        center.removePendingNotificationRequests(withIdentifiers: [classPrefix + id.uuidString])
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }
}
