import Foundation

/// A bundled article. The words ship with the app; nothing is fetched.
struct Article: Identifiable, Hashable, Sendable {
    let id: String
    let category: ArticleCategory
    let title: String
    let summary: String
    /// Asset catalog image name.
    let cover: String
    let minutes: Int
    let isPremium: Bool
    let sections: [ArticleSection]
}
