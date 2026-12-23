import Foundation
import SwiftData

/// One finished lesson. Replaying a lesson adds another row; the best one counts for stars.
@Model
final class LessonCompletion {
    var lessonID: String
    var courseID: Int
    /// 1 to 3.
    var stars: Int
    /// Steps with something to play, and how many of them the tuner heard.
    var playSteps: Int
    var heard: Int
    /// Longest run of steps heard in a row.
    var maxStreak: Int
    var completedAt: Date

    init(lessonID: String, courseID: Int, stars: Int, playSteps: Int, heard: Int, maxStreak: Int, completedAt: Date = .now) {
        self.lessonID = lessonID
        self.courseID = courseID
        self.stars = stars
        self.playSteps = playSteps
        self.heard = heard
        self.maxStreak = maxStreak
        self.completedAt = completedAt
    }
}
