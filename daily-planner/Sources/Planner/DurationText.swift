import Foundation

/// Durations as the planner writes them.
nonisolated enum DurationText {
    /// "15m", "1h", "1.5h", "2h 10m".
    static func short(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        if minutes % 60 == 0 { return "\(minutes / 60)h" }
        if minutes % 60 == 30 && minutes < 600 { return "\(minutes / 60).5h" }
        return "\(minutes / 60)h \(minutes % 60)m"
    }

    /// "15 min", "1 hr", "1 hr, 30 min".
    static func long(_ minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60
        switch (hours, rest) {
        case (0, _): return "\(rest) min"
        case (_, 0): return "\(hours) hr"
        default: return "\(hours) hr, \(rest) min"
        }
    }

    /// "4h 45m" for gaps and countdowns.
    static func gap(_ minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60
        if hours == 0 { return "\(rest)m" }
        return rest == 0 ? "\(hours)h" : "\(hours)h \(rest)m"
    }
}
