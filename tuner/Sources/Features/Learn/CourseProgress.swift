import Foundation

/// How far a course is, from the best stars per lesson.
struct CourseProgress: Hashable {
    let course: Course
    let stars: [String: Int]

    var lessonsDone: Int { course.lessons.filter { stars[$0.id] != nil }.count }
    var starsEarned: Int { course.lessons.reduce(0) { $0 + (stars[$1.id] ?? 0) } }
    var fraction: Double { course.lessons.isEmpty ? 0 : Double(lessonsDone) / Double(course.lessons.count) }
    var isStarted: Bool { lessonsDone > 0 }
    var isFinished: Bool { lessonsDone == course.lessons.count }

    /// The first lesson not done yet, or the first lesson to replay a finished course.
    var nextLesson: (chapter: Chapter, lesson: Lesson)? {
        for chapter in course.chapters {
            if let lesson = chapter.lessons.first(where: { stars[$0.id] == nil }) { return (chapter, lesson) }
        }
        guard let chapter = course.chapters.first, let lesson = chapter.lessons.first else { return nil }
        return (chapter, lesson)
    }
}
