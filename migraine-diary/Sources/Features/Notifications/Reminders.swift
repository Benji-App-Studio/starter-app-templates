import Foundation
import UserNotifications

/// Every reminder is scheduled on the phone. iOS is asked for permission only from the app's own
/// screens (the onboarding step and the switches in Reminders).
enum Reminders {
    nonisolated static let attackKey = "attackID"
    private static let dailyID = "daily-checkin"
    private static var center: UNUserNotificationCenter { .current() }

    /// How long after a dose the follow-up arrives, and the gap between "still going?" nudges.
    /// "Fast reminders" in the debug section shrinks both to a minute so they can be watched.
    static var followUpDelay: TimeInterval { fastMode ? 60 : 2 * 3600 }
    static var ongoingGap: TimeInterval { fastMode ? 90 : 4 * 3600 }
    static let ongoingCount = 3

    static var fastMode: Bool {
        get { UserDefaults.standard.bool(forKey: "debug.fastReminders") }
        set { UserDefaults.standard.set(newValue, forKey: "debug.fastReminders") }
    }

    /// Reads the current state without asking.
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

    /// The daily diary check-in, or none when it is off.
    static func applyDaily(_ settings: ReminderSettings) async {
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        guard settings.dailyOn else { return }
        let content = UNMutableNotificationContent()
        content.title = "A minute for your diary"
        content.body = "Good day or hard day, a quick note now makes the picture clearer later."
        content.sound = .default
        var components = DateComponents()
        components.hour = settings.hour
        components.minute = settings.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await center.add(UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger))
    }

    /// Replaces the follow-ups and nudges for one record with ones that match it now.
    static func schedule(for snapshot: AttackSnapshot, settings: ReminderSettings) async {
        await cancel(attackID: snapshot.id)
        let now = Date.now
        if settings.followUpsOn {
            for med in snapshot.medications where med.rating == .notRated {
                let fireAt = med.takenAt.addingTimeInterval(followUpDelay)
                guard fireAt > now else { continue }
                let content = content(title: "How did \(med.item.name) work?",
                                      body: "Tap to note whether it helped. It only takes a second.",
                                      attackID: snapshot.id)
                await add("follow-\(snapshot.id.uuidString)-\(med.item.uid)", content: content, at: fireAt)
            }
        }
        if settings.ongoingOn, snapshot.isOngoing {
            for index in 1...ongoingCount {
                let fireAt = snapshot.start.addingTimeInterval(ongoingGap * Double(index))
                guard fireAt > now else { continue }
                let content = content(title: "Is it still going?",
                                      body: "Your record is still open. Tap to add an end time, or update how you feel.",
                                      attackID: snapshot.id)
                await add("ongoing-\(snapshot.id.uuidString)-\(index)", content: content, at: fireAt)
            }
        }
    }

    /// Removes every pending reminder about one record.
    static func cancel(attackID: UUID) async {
        let prefix = attackID.uuidString
        let ids = await center.pendingNotificationRequests().map(\.identifier).filter { $0.contains(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    static func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private static func content(title: String, body: String, attackID: UUID) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = [attackKey: attackID.uuidString]
        return content
    }

    private static func add(_ id: String, content: UNMutableNotificationContent, at date: Date) async {
        let interval = max(date.timeIntervalSinceNow, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
}
