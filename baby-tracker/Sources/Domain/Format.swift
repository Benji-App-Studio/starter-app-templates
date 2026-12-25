import Foundation

/// Every duration, time and amount string in the app comes from here, so they read the same everywhere.
enum Format {
    /// "9m 23s", "1h 4m", "45s". Under a minute it always shows seconds, so a 3-second nap reads "3s", not "0m".
    static func duration(_ seconds: TimeInterval, showSeconds: Bool = true) -> String {
        let total = max(0, Int(seconds))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        if h > 0 { return m > 0 ? "\(h)h \(m)m" : "\(h)h" }
        if m > 0 { return showSeconds && s > 0 ? "\(m)m \(s)s" : "\(m)m" }
        return showSeconds || s > 0 ? "\(s)s" : "0m"
    }

    /// "09:23" or "1:04:09" for running timers.
    static func clock(_ seconds: Int) -> String {
        let h = seconds / 3600, m = (seconds % 3600) / 60, s = seconds % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }

    /// "9m ago", "2h 5m ago", "1d 3h ago", "just now".
    static func ago(_ date: Date, now: Date = .now) -> String {
        let seconds = now.timeIntervalSince(date)
        if seconds < 60 { return "just now" }
        if seconds >= 86_400 {
            let days = Int(seconds) / 86_400, hours = (Int(seconds) % 86_400) / 3600
            return hours > 0 ? "\(days)d \(hours)h ago" : "\(days)d ago"
        }
        return "\(duration(seconds, showSeconds: false)) ago"
    }

    static func time(_ date: Date) -> String {
        date.formatted(date: .omitted, time: .shortened)
    }

    /// "Today 3:00 PM", "Yesterday 7:10 AM", "Mon, Dec 1 3:00 PM".
    static func dayTime(_ date: Date) -> String {
        "\(day(date)) \(time(date))"
    }

    static func day(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// "7:00 AM" from minutes after midnight.
    static func minutesOfDay(_ minutes: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        return time(date)
    }

    static func temperature(_ celsius: Double) -> String {
        let measurement = Measurement(value: celsius, unit: UnitTemperature.celsius)
        return measurement.formatted(.measurement(width: .abbreviated, usage: .person, numberFormatStyle: .number.precision(.fractionLength(1))))
    }

    static func weight(_ kg: Double) -> String {
        Measurement(value: kg, unit: UnitMass.kilograms)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0...2))))
    }

    static func length(_ cm: Double) -> String {
        Measurement(value: cm, unit: UnitLength.centimeters)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(0...1))))
    }

    /// "3 weeks old", "4 months old", "Due in 5 weeks".
    static func age(birth: Date, isBorn: Bool, now: Date = .now) -> String {
        let calendar = Calendar.current
        if !isBorn {
            let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: birth)).day ?? 0
            if days <= 0 { return "Due any day" }
            if days == 1 { return "Due tomorrow" }
            return days < 14 ? "Due in \(days) days" : "Due in \(days / 7) weeks"
        }
        let parts = calendar.dateComponents([.year, .month, .day], from: birth, to: now)
        let years = parts.year ?? 0, months = parts.month ?? 0, days = parts.day ?? 0
        if years > 0 { return years == 1 && months == 0 ? "1 year old" : "\(years)y \(months)m old" }
        if months > 0 { return months == 1 ? "1 month old" : "\(months) months old" }
        let weeks = days / 7
        if weeks > 0 { return weeks == 1 ? "1 week old" : "\(weeks) weeks old" }
        return days == 1 ? "1 day old" : "\(days) days old"
    }

    /// "Age 9m 3d", shown under a checked milestone.
    static func ageShort(birth: Date, at date: Date) -> String {
        let parts = Calendar.current.dateComponents([.month, .day], from: birth, to: date)
        return "Age \(max(0, parts.month ?? 0))m \(max(0, parts.day ?? 0))d"
    }
}
