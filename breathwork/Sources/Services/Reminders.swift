import Foundation
import UserNotifications

enum NotificationPermission { case notAsked, granted, refused }

/// Local notifications only. Nothing leaves the phone.
enum Reminders {
    private static let prefix = "ebbly.reminder."
    /// Where a notification keeps the id of its breath.
    static let breathKey = "breath"

    static func permission() async -> NotificationPermission {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: .granted
        case .notDetermined: .notAsked
        default: .refused
        }
    }

    /// Asks iOS, once. After a no it only answers what iOS says.
    static func requestPermission() async -> NotificationPermission {
        let now = await permission()
        guard now == .notAsked else { return now }
        let yes = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        return yes ? .granted : .refused
    }

    /// Makes what iOS has planned the same as the reminders that are on.
    static func plan(_ reminders: [Reminder]) async {
        let wanted = reminders.filter(\.isOn).flatMap(requests)
        let center = UNUserNotificationCenter.current()
        let names = Set(wanted.map(\.identifier))
        let old = await center.pendingNotificationRequests().map(\.identifier)
            .filter { $0.hasPrefix(prefix) && !names.contains($0) }
        center.removePendingNotificationRequests(withIdentifiers: old)
        guard await permission() == .granted else { return }
        for request in wanted { try? await center.add(request) }
    }

    /// One notification for each weekday. A planned one with the same name is replaced by iOS.
    private static func requests(for reminder: Reminder) -> [UNNotificationRequest] {
        let uid = reminder.uid ?? UUID().uuidString
        if reminder.uid == nil { reminder.uid = uid }
        return reminder.weekdays.map { weekday in
            let content = UNMutableNotificationContent()
            content.title = "Time to breathe"
            content.body = "\(reminder.exerciseName) is ready for you."
            if let breath = reminder.exerciseID { content.userInfo = [breathKey: breath] }
            content.sound = .default
            let time = DateComponents(hour: reminder.hour, minute: reminder.minute, weekday: weekday)
            return UNNotificationRequest(identifier: "\(prefix)\(uid).\(weekday)", content: content,
                                         trigger: UNCalendarNotificationTrigger(dateMatching: time, repeats: true))
        }
    }

    static func clearAll() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
    }
}
