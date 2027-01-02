import Foundation

/// One stretch of the day's rope, from the sun post down to the moon post.
enum LineItem: Identifiable {
    case sun(minute: Int)
    case cloth(PlannerTask, clash: String?)
    case free(start: Int, end: Int)
    case moon(minute: Int)

    var id: String {
        switch self {
        case .sun: "sun"
        case .cloth(let task, _): task.id.uuidString
        case .free(let start, _): "free-\(start)"
        case .moon: "moon"
        }
    }

    var start: Int {
        switch self {
        case .sun(let minute), .moon(let minute): minute
        case .cloth(let task, _): task.startMinute
        case .free(let start, _): start
        }
    }

    var end: Int {
        switch self {
        case .sun(let minute), .moon(let minute): minute
        case .cloth(let task, _): task.endMinute
        case .free(_, let end): end
        }
    }
}
