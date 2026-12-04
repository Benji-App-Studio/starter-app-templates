import Foundation
import UserNotifications

/// Local notifications: workout previews on training days and the trial-ending reminder.
/// Nothing leaves the device.
enum Reminders {
    private static let previewPrefix = "setlog.preview."
    private static let trialID = "setlog.trial"

    /// Asks once; returns whether alerts are allowed.
    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        return granted ?? false
    }

    static func isAuthorized() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    /// One repeating preview per weekday (1 = Sunday … 7 = Saturday) at `minutes` after midnight.
    /// An empty `weekdays` list means every day.
    static func scheduleWorkoutPreviews(weekdays: [Int], minutes: Int, name: String) async {
        cancelWorkoutPreviews()
        let center = UNUserNotificationCenter.current()
        let days = weekdays.isEmpty ? Array(1...7) : weekdays
        for day in days {
            let content = UNMutableNotificationContent()
            content.title = name.isEmpty ? "Training day" : "Training day, \(name)"
            content.body = "Your next workout is ready. Log it to climb the ranks."
            content.sound = .default
            var components = DateComponents()
            components.weekday = day
            components.hour = minutes / 60
            components.minute = minutes % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(identifier: previewPrefix + String(day), content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    static func cancelWorkoutPreviews() {
        let ids = (1...7).map { previewPrefix + String($0) }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// Fires `daysBefore` days before a trial of `trialDays` that starts now ends.
    static func scheduleTrialReminder(daysBefore: Int, trialDays: Int, now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
        let seconds = Double(max(trialDays - daysBefore, 1)) * 86_400
        let fire = now.addingTimeInterval(seconds)
        let content = UNMutableNotificationContent()
        content.title = "Your free trial ends in \(daysBefore) days"
        content.body = "Keep Pro or cancel any time in Settings. No surprises."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: fire.timeIntervalSince(now), repeats: false)
        try? await center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
