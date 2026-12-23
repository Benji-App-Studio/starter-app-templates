import Foundation

struct Chapter: Identifiable, Hashable, Sendable {
    let number: Int
    let title: String
    let lessons: [Lesson]

    var id: Int { number }
}
