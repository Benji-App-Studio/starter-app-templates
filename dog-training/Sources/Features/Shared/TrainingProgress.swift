import Foundation

/// What the dog has done, gathered from SwiftData records: finished lessons, mastered commands and
/// the pledges. Built in views from their `@Query` results and passed down.
struct TrainingProgress {
    let lessons: Set<String>
    let commands: Set<String>
    let pledged: Bool

    init(records: [LessonRecord], mastered: [MasteredCommand], pledged: Bool) {
        lessons = Set(records.map(\.lessonID))
        commands = Set(mastered.map(\.commandID))
        self.pledged = pledged
    }

    func lessonsDone(in course: Course) -> Int {
        course.lessons.filter { lessons.contains($0.id) }.count
    }

    func isDone(_ course: Course) -> Bool {
        lessonsDone(in: course) == course.lessons.count
    }

    func isStarted(_ course: Course) -> Bool {
        lessonsDone(in: course) > 0
    }

    /// The first lesson not yet done, in order.
    func nextLesson(in course: Course) -> Lesson? {
        course.lessons.first { !lessons.contains($0.id) }
    }
}
