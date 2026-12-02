import Foundation

/// A non-negative interval split into whole days, hours, minutes and seconds.
nonisolated struct DurationParts: Equatable {
    static let minute: TimeInterval = 60
    static let hour: TimeInterval = 3_600
    static let day: TimeInterval = 86_400

    let days: Int
    let hours: Int
    let minutes: Int
    let seconds: Int

    init(_ interval: TimeInterval) {
        let total = max(0, Int(interval.rounded(.down)))
        days = total / 86_400
        hours = (total % 86_400) / 3_600
        minutes = (total % 3_600) / 60
        seconds = total % 60
    }

    /// "04:23:11" with hours, "23:11" without: the small clock under the counter.
    func clock(showsHours: Bool) -> String {
        let pieces = showsHours ? [hours, minutes, seconds] : [minutes, seconds]
        return pieces.map { $0.formatted(.number.precision(.integerLength(2)).grouping(.never)) }.joined(separator: ":")
    }

    /// Whole elapsed seconds, the value the live counter ticks on.
    static func wholeSeconds(_ interval: TimeInterval) -> Int {
        max(0, Int(interval.rounded(.down)))
    }
}
