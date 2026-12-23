import Foundation

/// One row of a day's timeline: a task, the free time between two tasks, or "now" inside a gap.
enum TimelineItem: Identifiable {
    case task(PlannerTask)
    case gap(start: Int, end: Int)
    case now(minute: Int, nextStart: Int?)

    var id: String {
        switch self {
        case .task(let task): task.id.uuidString
        case .gap(let start, _): "gap-\(start)"
        case .now: "now"
        }
    }
}
