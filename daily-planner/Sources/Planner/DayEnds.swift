import Foundation
import SwiftData

/// Writes when the day starts or ends: into the settings and into the post on the line.
enum DayEnds {
    static func set(_ anchor: TaskAnchor, clock: Int, alerts: [TaskAlert]?, model: AppModel, context: ModelContext) {
        let minute = anchor == .rise ? clock : bedMinute(clock, wake: model.wakeMinute)
        if anchor == .rise {
            model.wakeMinute = minute
            // The night moves along when the new morning is later than the old bedtime.
            let bed = bedMinute(model.bedMinute % 1440, wake: minute)
            if bed != model.bedMinute {
                model.bedMinute = bed
                FirstLine.setPost(.windDown, minute: bed, from: model.today, in: context)
            }
        } else {
            model.bedMinute = minute
        }
        FirstLine.setPost(anchor, minute: minute, from: model.today, alerts: alerts, in: context)
        TaskActions.save(context)
        model.tick()
    }

    /// A bedtime earlier on the clock than the morning is after midnight.
    static func bedMinute(_ clock: Int, wake: Int) -> Int {
        clock <= wake ? clock + 1440 : clock
    }
}
