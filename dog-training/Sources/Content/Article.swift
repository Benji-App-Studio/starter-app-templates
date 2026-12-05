import Foundation

/// A Wellbeing article from `Resources/Content/articles.json`.
nonisolated struct Article: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    let kind: ArticleKind
    let minutes: Int
    let pose: MascotPose
    let pages: [LessonPage]
}
