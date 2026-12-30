import Foundation

/// A length of time as one leading number with its unit, and the smaller units on a line.
nonisolated struct ClockFigure: Equatable, Sendable {
    let lead: Int
    let leadUnit: String
    let rest: String

    init(_ interval: TimeInterval) {
        let total = max(0, Int(interval))
        let (days, hours, minutes, seconds) = (total / 86_400, total % 86_400 / 3_600, total % 3_600 / 60, total % 60)
        if days > 0 {
            (lead, leadUnit) = (days, days == 1 ? "day" : "days")
            rest = "\(hours) h  \(minutes) min  \(Self.two(seconds)) s"
        } else if hours > 0 {
            (lead, leadUnit) = (hours, hours == 1 ? "hour" : "hours")
            rest = "\(minutes) min  \(Self.two(seconds)) s"
        } else {
            (lead, leadUnit) = (minutes, minutes == 1 ? "minute" : "minutes")
            rest = "\(Self.two(seconds)) s"
        }
    }

    /// Two digits, so the line does not change its width every ten seconds.
    private static func two(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
