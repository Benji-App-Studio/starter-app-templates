import Foundation

/// How times are written across the app.
nonisolated enum ReadingFormat {
    /// "2h 1m" (or "0h 21m").
    static func hoursMinutes(_ seconds: Int) -> String {
        "\(seconds / 3600)h \(seconds % 3600 / 60)m"
    }

    /// "2h 1m 25s".
    static func full(_ seconds: Int) -> String {
        "\(seconds / 3600)h \(seconds % 3600 / 60)m \(seconds % 60)s"
    }

    /// "00:21:05" for the session clock.
    static func clock(_ seconds: Int) -> String {
        String(format: "%02d:%02d:%02d", seconds / 3600, seconds % 3600 / 60, seconds % 60)
    }

    /// "45 min", "1h 20m": a short human length.
    static func short(_ seconds: Int) -> String {
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes) min" }
        return minutes % 60 == 0 ? "\(minutes / 60)h" : "\(minutes / 60)h \(minutes % 60)m"
    }

    static func decimal(_ value: Double?) -> String {
        guard let value else { return "–" }
        return value.formatted(.number.precision(.fractionLength(1)))
    }
}
