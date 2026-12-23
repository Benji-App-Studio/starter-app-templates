import Foundation

/// One page of the feed: a library line with the name filled in, or one of the person's own.
struct FeedItem: Identifiable, Hashable {
    /// A library id, or "own:<uuid>".
    let id: String
    let text: String
}
