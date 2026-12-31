import Foundation

/// The reminders that should be planned now: one a day at your time, but not on a day you already
/// stretched, and one for each scheduled class that asked for it.
struct ReminderPlan: Hashable {
    /// Minutes after midnight, or nil when the daily reminder is off.
    var dailyAt: Int?
    var hasStretchedToday = false
    /// Your next class, for the text of the next reminder.
    var next: String?
    var classes: [Planned] = []

    struct Planned: Hashable {
        let id: String
        let title: String
        let date: Date
    }

    struct Reminder: Identifiable, Hashable {
        let id: String
        let title: String
        let body: String
        let date: Date
    }

    private static let days = 30

    func reminders(now: Date, calendar: Calendar = .current) -> [Reminder] {
        let planned = classes.filter { $0.date > now }.prefix(30).map {
            Reminder(id: "class-\($0.id)", title: $0.title, body: "The class you planned starts now.", date: $0.date)
        }
        return daily(now: now, calendar: calendar) + planned
    }

    /// When the next daily reminder comes.
    func firstDaily(now: Date, calendar: Calendar = .current) -> Date? {
        dailyDates(now: now, calendar: calendar).first
    }

    private func dailyDates(now: Date, calendar: Calendar) -> [Date] {
        guard let dailyAt else { return [] }
        let today = calendar.startOfDay(for: now)
        return (0..<Self.days).compactMap { offset -> Date? in
            if offset == 0, hasStretchedToday { return nil }
            guard let day = calendar.date(byAdding: .day, value: offset, to: today),
                  let date = calendar.date(bySettingHour: dailyAt / 60, minute: dailyAt % 60, second: 0, of: day),
                  date > now else { return nil }
            return date
        }
    }

    private func daily(now: Date, calendar: Calendar) -> [Reminder] {
        dailyDates(now: now, calendar: calendar).enumerated().map { index, date in
            // Only the next one can name the class. After that you may be further.
            Reminder(id: "daily-\(index)", title: "Time to stretch",
                     body: index == 0 ? next ?? Self.general : Self.general, date: date)
        }
    }

    private static let general = "A few minutes on the mat is enough. Noa has a class ready."
}
