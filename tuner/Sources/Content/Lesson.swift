import Foundation

struct Lesson: Identifiable, Hashable, Sendable {
    /// "c1-l3": course and lesson number, stable across releases so saved stars stay attached.
    let id: String
    let number: Int
    let title: String
    let steps: [LessonStep]

    var playSteps: Int { steps.filter(\.isPlayable).count }
}
