import Foundation

/// The two duration formats the app uses, ported rule for rule from the original template.
nonisolated enum DurationText {
    /// "12 days", "1 day 4 hours", "3 hours", "12 minutes". Two largest units at most.
    static func long(_ interval: TimeInterval) -> String {
        let parts = DurationParts(interval)
        var words: [String] = []
        if parts.days > 0 {
            words.append(plural(parts.days, "day"))
        }
        if parts.hours > 0 && parts.days < 7 {
            words.append(plural(parts.hours, "hour"))
        }
        if parts.days == 0 && parts.hours < 3 && !(parts.hours > 0 && parts.minutes == 0) {
            // Under an hour always shows at least "1 minute"; "2 hours" drops a zero-minute tail.
            words.append(plural(max(1, parts.minutes), "minute"))
        }
        return words.prefix(2).joined(separator: " ")
    }

    /// "4d 12h", "3h 5m", "12m" for compact spots.
    static func short(_ interval: TimeInterval) -> String {
        let parts = DurationParts(interval)
        if parts.days > 0 {
            return "\(parts.days)d \(parts.hours)h"
        }
        if parts.hours > 0 {
            return "\(parts.hours)h \(parts.minutes)m"
        }
        return "\(max(1, parts.minutes))m"
    }

    /// Whole days once there is a day to count, hours before that: the big History number.
    static func big(_ interval: TimeInterval) -> (value: Int, unit: String) {
        let parts = DurationParts(interval)
        if parts.days >= 1 {
            return (parts.days, parts.days == 1 ? "day" : "days")
        }
        return (parts.hours, parts.hours == 1 ? "hour" : "hours")
    }

    private static func plural(_ count: Int, _ unit: String) -> String {
        "\(count) \(unit)\(count == 1 ? "" : "s")"
    }
}
