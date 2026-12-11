import Foundation

/// Something other than medication the person tried, and how they felt it went.
struct ReliefTried: Codable, Hashable, Identifiable, Sendable {
    var item: ItemRef
    var rating: ReliefRating = .notRated

    var id: String { item.uid }
}
