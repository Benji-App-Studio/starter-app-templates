import Foundation

/// One line of a task's checklist.
struct Subtask: Identifiable, Codable, Hashable, Sendable {
    var id = UUID()
    var title: String
    var isDone = false
}
