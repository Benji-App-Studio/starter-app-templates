import Foundation

/// A card that opens a list of articles ("Gua Sha Introduction: 4 articles").
struct ArticleCollection: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let about: String
    let art: String
    var tint: Tint = .butter
    let articles: [Article]
}
