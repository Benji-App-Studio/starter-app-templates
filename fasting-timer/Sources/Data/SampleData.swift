import Foundation
import SwiftData

/// Two weeks of plausible fasts for App Store screenshots and demos. Settings shows the row in
/// debug builds only. Yesterday and the five days before it reach their goal, so the streak reads 6.
enum SampleData {
    /// Days ago the fast ended, hours fasted, plan.
    private static let rows: [(daysAgo: Int, hours: Double, protocolID: String)] = [
        (1, 16.4, "16:8"), (2, 17.1, "16:8"), (3, 16.0, "16:8"), (4, 18.3, "18:6"),
        (5, 16.6, "16:8"), (6, 16.2, "16:8"), (7, 13.2, "16:8"), (9, 16.8, "16:8"),
        (10, 14.5, "14:10"), (11, 16.1, "16:8"), (13, 15.9, "16:8"), (14, 16.3, "16:8"),
    ]

    static func load(into context: ModelContext, startHour: Int, now: Date = .now) {
        let calendar = Calendar.current
        for row in rows {
            guard let day = calendar.date(byAdding: .day, value: -row.daysAgo - 1, to: now),
                  let startedAt = calendar.date(
                    bySettingHour: startHour,
                    minute: 10 + (row.daysAgo % 4) * 7,
                    second: 0,
                    of: day
                  ) else { continue }
            let endedAt = startedAt.addingTimeInterval(row.hours * 3600 + Double(row.daysAgo % 3) * 4 * 60)
            let plan = FastingProtocol.with(id: row.protocolID)
            context.insert(Fast(protocolID: plan.id, goalHours: plan.fastHours, startedAt: startedAt, endedAt: endedAt))
        }
    }
}
