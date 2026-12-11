import Foundation

/// A single read in Insights.
struct Article: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let cover: String
    let minutes: Int
    let paragraphs: [String]
    var action: LessonAction?
}
