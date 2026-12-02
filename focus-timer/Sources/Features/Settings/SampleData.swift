import Foundation
import SwiftData

/// Two weeks of believable sessions, for screenshots and for seeing History filled. Debug only.
enum SampleData {
    private static let labels = ["Deep work", "Reading", "Writing", "Planning"]
    /// Sessions per day, oldest first.
    private static let perDay = [3, 4, 2, 0, 5, 3, 1, 4, 2, 3, 0, 4, 3, 2]
    /// Minutes between the end of one sample session and the start of the next.
    private static let gapMinutes = 20
    private static let firstSessionHour = 9

    static func insert(into context: ModelContext, focusMinutes: Int, now: Date = .now, calendar: Calendar = .current) {
        for (offset, count) in perDay.enumerated() {
            let daysAgo = perDay.count - 1 - offset
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now),
                  let morning = calendar.date(bySettingHour: firstSessionHour, minute: 0, second: 0, of: day) else { continue }
            for index in 0..<count {
                let startedAt = morning.addingTimeInterval(TimeInterval(index * (focusMinutes + gapMinutes) * 60))
                let endedAt = startedAt.addingTimeInterval(TimeInterval(focusMinutes * 60))
                guard endedAt < now else { continue }
                let label = labels[(daysAgo + index) % labels.count]
                context.insert(FocusSession(label: label, minutes: focusMinutes, startedAt: startedAt, endedAt: endedAt))
            }
        }
        try? context.save()
    }
}
