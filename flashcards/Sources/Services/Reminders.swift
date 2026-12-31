import SwiftData
import UserNotifications

/// Local notifications on the days that have cards to review, with the number of cards. Nothing leaves
/// the phone. iOS keeps 64 at most, so the coming days are planned again each time the app closes.
enum Reminders {
    private static let daysAhead = 30

    /// Asks once; later calls return the stored answer without showing the prompt again.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Plans the coming days again. The count for a day is what waits then if nothing is studied before:
    /// reviews, and new cards up to the daily goal.
    static func refresh(in context: ModelContext, model: AppModel, now: Date = .now) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard model.remindersOn else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let live = FetchDescriptor<Deck>(predicate: #Predicate { !$0.isArchived })
        let forecast = Forecast(cards: ((try? context.fetch(live)) ?? []).flatMap(\.activeCards), days: daysAhead, now: now)
        let answers = FetchDescriptor<ReviewLog>(predicate: #Predicate { $0.date >= today })
        let studied = Set(((try? context.fetch(answers)) ?? []).map(\.cardID)).count
        for (offset, reviews) in forecast.waiting.enumerated() {
            let room = max(0, model.dailyGoal - reviews - (offset == 0 ? studied : 0))
            let count = reviews + min(forecast.new, room)
            guard count > 0, let day = calendar.date(byAdding: .day, value: offset, to: today),
                  let time = calendar.date(bySettingHour: model.reminderMinutes / 60, minute: model.reminderMinutes % 60, second: 0, of: day),
                  time > now else { continue }
            let content = UNMutableNotificationContent()
            content.title = count == 1 ? "1 card is ready" : "\(count) cards are ready"
            content.body = "A few minutes now, and you keep \(count == 1 ? "it" : "them") for weeks."
            content.sound = .default
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: time)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: "study-\(offset)", content: content, trigger: trigger))
        }
    }
}
