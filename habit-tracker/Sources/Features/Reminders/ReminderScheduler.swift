import Foundation
import SwiftData
import UserNotifications

/// Per-habit reminders with UserNotifications: on the habit's days, at its time, and not for a day that
/// is already done. The system prompt is never shown cold: the app says first what it will send.
///
/// iOS keeps at most 64 planned notifications. A habit that is due every day takes one; a habit with
/// chosen days takes one for each; a habit that is done today takes its days one by one, with today's
/// moved to next week. When that would be too many, a habit gets only its next reminder; the one after is
/// planned when the app is opened.
enum ReminderScheduler {
    static let body = "One day of ink is waiting."
    private static let limit = 60

    private static var running: Task<Void, Never>?
    private static var center: UNUserNotificationCenter { .current() }

    /// Asks the system for permission. Only called from a button that says "Allow notifications".
    static func requestPermission() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Where permission stands right now, without asking.
    static func access() async -> NotificationAccess {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .allowed
        }
    }

    /// Plans all reminders again from what is saved. Called after every write and on every return to the app.
    static func refresh(from context: ModelContext) {
        let today = Day.today
        let enabled = UserDefaults.standard.bool(forKey: AppModel.Keys.remindersEnabled)
        let plans = enabled ? ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).map { $0.reminderPlan(today: today) } : []
        // One after the other: two plans at once could leave reminders of both.
        running = Task { [previous = running] in
            await previous?.value
            await plan(plans, today: today)
        }
    }

    private static func plan(_ plans: [ReminderPlan], today: Day) async {
        center.removeAllPendingNotificationRequests()
        var used = 0
        for plan in plans {
            guard let time = plan.time, !plan.days.isEmpty else { continue }
            var triggers = triggers(for: plan, at: time, today: today)
            if used + triggers.count > limit {
                triggers = ["next": once(on: nextDay(for: plan, at: time, today: today), at: time)]
            }
            used += triggers.count
            let content = UNMutableNotificationContent()
            content.title = plan.name
            content.body = body
            content.sound = .default
            for (name, trigger) in triggers {
                try? await center.add(UNNotificationRequest(identifier: "habit-\(plan.habitID.uuidString)-\(name)", content: content, trigger: trigger))
            }
        }
    }

    private static func triggers(for plan: ReminderPlan, at time: ClockTime, today: Day) -> [String: UNCalendarNotificationTrigger] {
        var clock = DateComponents(hour: time.hour, minute: time.minute)
        if plan.days == Weekdays.everyDay, !plan.isSettledToday {
            return ["daily": UNCalendarNotificationTrigger(dateMatching: clock, repeats: true)]
        }
        var triggers: [String: UNCalendarNotificationTrigger] = [:]
        for weekday in plan.days {
            if plan.isSettledToday, weekday == today.weekday {
                triggers["next"] = once(on: today + 7, at: time)
            } else {
                // DateComponents counts weekdays from 1 = Sunday; habits store 0 = Sunday.
                clock.weekday = weekday + 1
                triggers["\(weekday)"] = UNCalendarNotificationTrigger(dateMatching: clock, repeats: true)
            }
        }
        return triggers
    }

    private static func once(on day: Day, at time: ClockTime) -> UNCalendarNotificationTrigger {
        var date = Day.calendar.dateComponents([.year, .month, .day], from: day.start)
        date.hour = time.hour
        date.minute = time.minute
        return UNCalendarNotificationTrigger(dateMatching: date, repeats: false)
    }

    /// The first day, from today on, that is due and whose time has not passed.
    private static func nextDay(for plan: ReminderPlan, at time: ClockTime, today: Day) -> Day {
        let now = Calendar.current.dateComponents([.hour, .minute], from: .now)
        let hasPassed = (now.hour ?? 0, now.minute ?? 0) >= (time.hour, time.minute)
        let first = plan.isSettledToday || hasPassed ? today + 1 : today
        return (0..<7).map { first + $0 }.first { plan.days.contains($0.weekday) } ?? first
    }
}
