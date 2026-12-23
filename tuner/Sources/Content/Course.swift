import Foundation

/// A guitar course: a cover, chapters of lessons. Course 1 is free; the rest are Pro.
struct Course: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let subtitle: String
    /// Cover image in the asset catalog.
    let cover: String
    let chapters: [Chapter]

    var isFree: Bool { id == 1 }
    var lessons: [Lesson] { chapters.flatMap(\.lessons) }
    var maxStars: Int { lessons.count * 3 }
}
