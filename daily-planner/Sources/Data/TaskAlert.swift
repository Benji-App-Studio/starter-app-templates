import Foundation

/// When a task alerts: at its start, at its end, or some minutes before it starts.
enum TaskAlert: Hashable, Codable, Sendable, Identifiable, Comparable {
    case atStart
    case atEnd
    case before(minutes: Int)

    var id: String {
        switch self {
        case .atStart: "start"
        case .atEnd: "end"
        case .before(let minutes): "before-\(minutes)"
        }
    }

    var title: String {
        switch self {
        case .atStart: "At start of task"
        case .atEnd: "At end of task"
        case .before(let minutes): "\(DurationText.short(minutes)) before start"
        }
    }

    /// Minutes after the task's start time the alert fires (negative is before).
    func offset(duration: Int) -> Int {
        switch self {
        case .atStart: 0
        case .atEnd: duration
        case .before(let minutes): -minutes
        }
    }

    private var order: Int {
        switch self {
        case .before(let minutes): -minutes
        case .atStart: 0
        case .atEnd: 100_000
        }
    }

    static func < (lhs: TaskAlert, rhs: TaskAlert) -> Bool { lhs.order < rhs.order }

    /// The three rows every new task starts with; the first is on by default.
    static let defaults: [TaskAlert] = [.atStart, .atEnd, .before(minutes: 5)]
}
