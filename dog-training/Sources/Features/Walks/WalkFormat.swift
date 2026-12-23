import Foundation

/// Distances and times as the walk screens show them.
enum WalkFormat {
    static func distance(_ meters: Double, kilometres: Bool) -> String {
        let value = kilometres ? meters / 1000 : meters / 1609.344
        return "\(value.formatted(.number.precision(.fractionLength(value < 10 ? 2 : 1)))) \(kilometres ? "km" : "mi")"
    }

    static func duration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 { return "\(hours) h \(minutes) min" }
        return minutes > 0 ? "\(minutes) min" : "\(seconds) s"
    }

    static func clock(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: seconds >= 3600 ? .hourMinuteSecond : .minuteSecond))
    }
}
