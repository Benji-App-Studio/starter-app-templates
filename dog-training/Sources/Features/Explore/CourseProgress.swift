import Foundation

/// How far a course is, in words and as a part of one.
struct CourseProgress {
    let course: Course
    let done: Int

    var isComplete: Bool { done >= course.lessons.count }
    var value: Double { Double(done) / Double(max(course.lessons.count, 1)) }

    var title: String {
        if isComplete { return "Completed" }
        if done > 0 { return "\(done) of \(course.lessons.count) lessons" }
        return course.lessons.count == 1 ? "1 lesson" : "\(course.lessons.count) lessons"
    }

    func spoken(isLocked: Bool) -> String {
        let progress = isComplete ? "Completed" : done == 0 ? "Not started" : "\(done) of \(course.lessons.count) lessons done"
        return isLocked ? "\(progress), included with a subscription" : progress
    }
}
