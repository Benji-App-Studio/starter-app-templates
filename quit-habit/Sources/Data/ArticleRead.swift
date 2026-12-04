import Foundation
import SwiftData

/// An Explore article the person marked as read.
@Model
final class ArticleRead {
    var articleID: String
    var date: Date

    init(articleID: String, date: Date = .now) {
        self.articleID = articleID
        self.date = date
    }
}
