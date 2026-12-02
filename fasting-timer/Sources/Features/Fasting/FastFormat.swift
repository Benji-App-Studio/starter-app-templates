import Foundation

/// Every way a time or duration is written in the app.
enum FastFormat {
    /// "16h 12m", "45m" or "0m".
    static func duration(_ interval: TimeInterval) -> String {
        let totalMinutes = max(0, Int(interval / 60))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }

    /// "10:12:45" for the running timer.
    static func clock(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval))
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        let pad = { (value: Int) in value < 10 ? "0\(value)" : "\(value)" }
        return "\(total / 3600):\(pad(minutes)):\(pad(seconds))"
    }

    /// "8:12 PM" in the device's clock format.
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

    /// "Mon" for the chart axis.
    static func weekday(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated))
    }

    /// "Tuesday, Dec 2" above the ring.
    static func longDay(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())
    }
}
