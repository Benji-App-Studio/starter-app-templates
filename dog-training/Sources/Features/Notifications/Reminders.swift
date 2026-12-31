import Foundation
import UserNotifications

/// Every notification the app sends: the training reminder on the chosen days, and a notice before
/// each calendar event that asks for one. iOS is asked for permission only from the app's own
/// screens ("Stay on track!", the reminder switch, an event's notification), never cold.
///
/// What iOS has waiting is always rebuilt from a `ReminderPlan`: when something in it changes, when the
/// app comes back, and when permission is given. So nothing is left behind and nothing runs out.
enum Reminders {
    /// How many dates ahead an event gets that iOS cannot repeat by itself.
    private static let datedCount = 6
    /// iOS keeps 64 waiting notifications for an app.
    private static let limit = 64
    private static var center: UNUserNotificationCenter { .current() }
    private static var plan: ReminderPlan?
    private static var work: Task<Void, Never>?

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
        if granted, let plan { apply(plan) }
        return granted ? .granted : .denied
    }

    /// Replaces everything that waits with this plan. A newer plan ends the work on an older one.
    static func apply(_ next: ReminderPlan) {
        plan = next
        let earlier = work
        earlier?.cancel()
        work = Task {
            await earlier?.value
            guard await currentPermission() == .granted, !Task.isCancelled else { return }
            center.removeAllPendingNotificationRequests()
            for request in requests(for: next, now: .now) {
                guard !Task.isCancelled else { return }
                try? await center.add(request)
            }
        }
    }

    static func cancelAll() {
        plan = nil
        work?.cancel()
        center.removeAllPendingNotificationRequests()
    }

    /// The repeating ones first, then the dated ones that come soonest, up to what iOS keeps.
    private static func requests(for plan: ReminderPlan, now: Date) -> [UNNotificationRequest] {
        var repeating: [UNNotificationRequest] = []
        var dated: [(date: Date, request: UNNotificationRequest)] = []
        if plan.training.isOn {
            let body = "A few minutes with \(plan.dogName) keeps the plan moving. Today's steps are ready."
            for weekday in plan.training.weekdays.sorted() {
                let parts = DateComponents(hour: plan.training.hour, minute: plan.training.minute, weekday: weekday)
                repeating.append(request("training-\(weekday)", title: "Training time", body: body, at: parts, repeats: true))
            }
        }
        for event in plan.events {
            let dates = event.next(datedCount, after: now)
            // iOS starts a repeating notice at once, so it is used only when its first one is the right one.
            if let parts = event.repeatingParts,
               UNCalendarNotificationTrigger(dateMatching: parts, repeats: true).nextTriggerDate() == dates.first {
                repeating.append(request(event.id, title: event.title, body: event.body, at: parts, repeats: true))
                continue
            }
            for (step, date) in dates.enumerated() {
                let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
                dated.append((date, request("\(event.id)-\(step)", title: event.title, body: event.body, at: parts, repeats: false)))
            }
        }
        return Array((repeating + dated.sorted { $0.date < $1.date }.map(\.request)).prefix(limit))
    }

    private static func request(_ id: String, title: String, body: String, at parts: DateComponents, repeats: Bool) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: repeats))
    }
}
