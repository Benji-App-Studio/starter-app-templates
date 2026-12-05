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

/// A card handed to the share screen: the words and what they are dressed in.
struct SharedCard: Identifiable, Hashable {
    var id: String { item.id }
    let item: FeedItem
    let theme: CardTheme
}
