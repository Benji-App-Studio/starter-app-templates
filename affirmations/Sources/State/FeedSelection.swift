import Foundation

enum FeedSelection {
    static let general = "general"
    static let favorites = "favorites"
    static let own = "own"
    static let mix = "mix"
    static let special = [general, favorites, own, mix]
}
