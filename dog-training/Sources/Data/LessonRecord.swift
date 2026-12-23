import Foundation
import SwiftData

/// A finished lesson, with the "Was it helpful?" answer when given.
@Model
final class LessonRecord {
    var lessonID: String
    var completedAt: Date
    /// -1 not helpful, 0 not sure, 1 helpful; nil when skipped.
    var rating: Int?

    init(lessonID: String, completedAt: Date = .now, rating: Int? = nil) {
        self.lessonID = lessonID
        self.completedAt = completedAt
        self.rating = rating
    }
}
