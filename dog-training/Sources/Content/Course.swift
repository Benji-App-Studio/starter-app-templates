import Foundation

/// A course from `Resources/Content/courses.json`. Troubleshooting courses name the onboarding
/// issue they answer, so the plan puts them first for owners who picked it.
nonisolated struct Course: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let kind: CourseKind
    let pose: MascotPose
    /// Open without a subscription.
    let isFree: Bool
    var issue: String?
    let lessons: [Lesson]

    var minutes: Int { lessons.reduce(0) { $0 + $1.minutes } }
}
