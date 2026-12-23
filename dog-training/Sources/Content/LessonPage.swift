import Foundation

/// One page of a lesson, a command's steps or an article: a heading, a short paragraph, an
/// optional picture of Biscuit and an optional tip.
nonisolated struct LessonPage: Codable, Hashable, Sendable {
    let title: String
    let text: String
    var pose: MascotPose?
    var tip: String?
}
