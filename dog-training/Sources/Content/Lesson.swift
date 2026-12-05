import Foundation

/// A written lesson inside a course. A checklist lesson adds rows the owner ticks off.
nonisolated struct Lesson: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let minutes: Int
    let pages: [LessonPage]
    var checklist: [String]?
}
