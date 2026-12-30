import SwiftUI

/// A clock that ticks every `interval`, or stands still when nobody can see it.
struct TickSchedule: TimelineSchedule {
    let interval: TimeInterval
    let isRunning: Bool

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        var next: Date? = startDate
        return AnyIterator {
            defer { next = isRunning ? next?.addingTimeInterval(interval) : nil }
            return next
        }
    }
}
