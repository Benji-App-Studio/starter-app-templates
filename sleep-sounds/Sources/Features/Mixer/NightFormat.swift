import Foundation

/// The few ways time is written in the app, matching the original template word for word.
enum NightFormat {
    /// "45 min", "1 h 30 min", or "Off" for the timer setting.
    static func timer(_ minutes: Int?) -> String {
        guard let minutes else { return "Off" }
        if minutes < 60 { return "\(minutes) min" }
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60) h" : "\(minutes / 60) h \(rest) min"
    }

    /// "fades out after 45 min" or "plays all night": how a mix with this timer ends.
    static func ending(_ minutes: Int?) -> String {
        minutes.map { "fades out after \(timer($0))" } ?? "plays all night"
    }

    /// "44:59" or "1:29:59" for a running countdown.
    static func countdown(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let rest = seconds % 60
        let mm = hours > 0 ? twoDigits(minutes) : String(minutes)
        return (hours > 0 ? "\(hours):" : "") + "\(mm):\(twoDigits(rest))"
    }

    /// "1 h 12 min" or "35 min" for a length of time already spent; never under a minute.
    static func duration(_ interval: TimeInterval) -> String {
        timer(max(1, Int((interval / 60).rounded())))
    }

    /// "30 s", "1 min", "2 min" for the fade-out length.
    static func fade(_ seconds: Int) -> String {
        seconds < 60 ? "\(seconds) s" : timer(seconds / 60)
    }

    /// "Tonight", "Last night", or "Tue, Nov 24" for when a night started.
    static func night(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents(
            [.day],
            from: NightCalendar.night(of: date, calendar: calendar),
            to: NightCalendar.night(of: now, calendar: calendar)
        ).day ?? 0
        if days <= 0 { return "Tonight" }
        if days == 1 { return "Last night" }
        return date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    private static func twoDigits(_ value: Int) -> String {
        value < 10 ? "0\(value)" : String(value)
    }
}

extension NightFormat {
    /// "8h 30m", "8h": a sleep goal.
    static func goal(_ minutes: Int) -> String {
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60)h" : "\(minutes / 60)h \(rest)m"
    }

    /// The ruler's bubble: "8h30", "7h", "9h15".
    static func goalCompact(_ minutes: Int) -> String {
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60)h" : "\(minutes / 60)h\(String(format: "%02d", rest))"
    }
}
