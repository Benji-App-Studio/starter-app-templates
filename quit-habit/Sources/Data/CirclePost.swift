import Foundation
import SwiftData

/// A post in the Circle tab. Stored on this iPhone by `LocalCommunityService`.
@Model
final class CirclePost {
    var date: Date
    var title: String
    var body: String
    var category: String
    var liked: Bool

    init(date: Date = .now, title: String, body: String, category: CircleCategory, liked: Bool = false) {
        self.date = date
        self.title = title
        self.body = body
        self.category = category.rawValue
        self.liked = liked
    }

    var categoryValue: CircleCategory { CircleCategory(rawValue: category) ?? .journey }
}
