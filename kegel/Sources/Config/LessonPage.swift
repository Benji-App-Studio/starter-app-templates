import Foundation

struct LessonPage: Identifiable, Sendable {
    var id: String { title }
    let art: String
    let title: String
    let body: String
}
