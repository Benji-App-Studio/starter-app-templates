import Foundation

/// A lesson to open full screen, with where it sits.
struct LessonLaunch: Identifiable, Hashable {
    let course: Course
    let chapter: Chapter
    let lesson: Lesson

    var id: String { lesson.id }
}
