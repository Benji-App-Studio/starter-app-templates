import Foundation

/// A row of article cards on Explore. The first article of each section is free.
nonisolated struct ExploreSection: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let intro: String
    let art: Art
    let articles: [Article]

    func isFree(_ article: Article) -> Bool { articles.first?.id == article.id }
}
