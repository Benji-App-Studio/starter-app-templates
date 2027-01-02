import Foundation

/// Finds the next place on the line where something fits.
enum FreeTime {
    static func next(for task: PlannerTask, tasks: [PlannerTask], model: AppModel,
                     onlyToday: Bool = false) -> (day: Date, minute: Int) {
        let length = max(task.duration, 15)
        for offset in 0...(onlyToday ? 0 : 30) {
            let day = PlanDay.adding(offset, to: model.today)
            let ends = LinePlan.ends(tasks, on: day, wake: model.wakeMinute, bed: model.bedMinute)
            let after = offset == 0 ? max(ends.wake, model.nowMinute) : ends.wake
            let others = LinePlan.things(tasks, on: day).filter { $0.id != task.id && !$0.isDone(on: day) }
            if let minute = LinePlan.firstFree(length, in: others, after: after, bed: ends.bed) { return (day, minute) }
        }
        // No room today: now, next to whatever else hangs there.
        return (model.today, min(max((model.nowMinute + 4) / 5 * 5, model.wakeMinute), max(model.bedMinute, 1435)))
    }
}
