import Foundation

/// Distances and times as the walk screens show them.
enum WalkFormat {
    static func distance(_ meters: Double, kilometres: Bool) -> String {
        let value = kilometres ? meters / 1000 : meters / 1609.344
        return "\(value.formatted(.number.precision(.fractionLength(value < 1 && value > 0 ? 2 : 1)))) \(kilometres ? "km" : "mi")"
    }

    static func duration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 { return "\(hours) h \(minutes) min" }
        if seconds == 0 { return "0 min" }
        return minutes > 0 ? "\(minutes) min" : "\(seconds) s"
    }

    /// "Morning walk", "Afternoon walk" or "Evening walk" from the start time.
    static func name(for start: Date) -> String {
        let hour = Calendar.current.component(.hour, from: start)
        return hour < 12 ? "Morning walk" : hour < 17 ? "Afternoon walk" : "Evening walk"
    }

    static func clock(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: seconds >= 3600 ? .hourMinuteSecond : .minuteSecond))
    }
}
