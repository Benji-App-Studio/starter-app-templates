import Foundation

/// Every way a time or a length of time is written in the app.
enum FastFormat {
    /// "16 h 12 min", "16 h" or "45 min".
    static func duration(_ interval: TimeInterval) -> String {
        let (hours, minutes) = parts(interval)
        switch (hours, minutes) {
        case (0, _): return "\(minutes) min"
        case (_, 0): return "\(hours) h"
        default: return "\(hours) h \(minutes) min"
        }
    }

    /// Whole hours and minutes.
    static func parts(_ interval: TimeInterval) -> (hours: Int, minutes: Int) {
        let total = max(0, Int(interval / 60))
        return (total / 60, total % 60)
    }

    /// For VoiceOver: "16 hours 12 minutes".
    static func spoken(_ interval: TimeInterval) -> String {
        Duration.seconds(max(0, (interval / 60).rounded(.down) * 60)).formatted(.units(allowed: [.hours, .minutes], width: .wide))
    }

    /// "8:12 PM" in the clock of the phone.
    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// "Today", "Yesterday", "Tomorrow" or "Wed, Nov 26".
    static func day(_ date: Date, now: Date) -> String {
        switch FastCalendar.dayNumber(date) - FastCalendar.dayNumber(now) {
        case 0: "Today"
        case -1: "Yesterday"
        case 1: "Tomorrow"
        default: date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        }
    }

    /// "7:30 PM" today, "yesterday 7:30 PM" or "Wed, Nov 26 7:30 PM".
    static func moment(_ date: Date, now: Date) -> String {
        switch FastCalendar.dayNumber(date) - FastCalendar.dayNumber(now) {
        case 0: time(date)
        case -1: "yesterday \(time(date))"
        case 1: "tomorrow \(time(date))"
        default: "\(day(date, now: now)) \(time(date))"
        }
    }

    /// "at 7:30 PM", "tomorrow at 7:30 PM" or "on Wed, Nov 26 at 7:30 PM".
    static func at(_ date: Date, now: Date) -> String {
        switch FastCalendar.dayNumber(date) - FastCalendar.dayNumber(now) {
        case 0: "at \(time(date))"
        case -1: "yesterday at \(time(date))"
        case 1: "tomorrow at \(time(date))"
        default: "on \(day(date, now: now)) at \(time(date))"
        }
    }

    /// Minutes after midnight as a time.
    static func time(minutes: Int) -> String {
        time(FastCalendar.time(hour: minutes / 60 % 24, minute: minutes % 60))
    }

    /// "16.2 h", for facts that stand side by side. Under an hour "25 min".
    static func hours(_ seconds: TimeInterval) -> String {
        guard seconds >= 3600 else { return "\(Int(seconds / 60)) min" }
        return (seconds / 3600).formatted(.number.precision(.fractionLength(0...1))) + " h"
    }
}
