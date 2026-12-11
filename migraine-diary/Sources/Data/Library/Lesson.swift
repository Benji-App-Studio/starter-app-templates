import Foundation

/// One short read inside a program.
struct Lesson: Identifiable, Hashable {
    let id: String
    let title: String
    let minutes: Int
    let paragraphs: [String]
    var action: LessonAction?
}
