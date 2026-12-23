import Foundation

/// The sheets the feed can raise. One at a time.
enum FeedSheet: Identifiable, Hashable {
    case categories
    case themes
    case profile
    case streak
    case shareNudge(FeedItem)
    case trialStarted

    var id: String {
        switch self {
        case .categories: "categories"
        case .themes: "themes"
        case .profile: "profile"
        case .streak: "streak"
        case .shareNudge: "shareNudge"
        case .trialStarted: "trialStarted"
        }
    }
}
