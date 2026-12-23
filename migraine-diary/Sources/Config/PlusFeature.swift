import Foundation

/// One line of what Hushday Plus adds, shown on the paywall carousel.
struct PlusFeature: Identifiable, Sendable {
    let symbol: String
    let title: String
    let detail: String

    var id: String { title }
}
