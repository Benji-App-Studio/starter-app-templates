import Foundation

/// An icon and a line: the benefits page and the paywall's fallback list.
struct Benefit: Identifiable, Hashable {
    var id: String { text }
    let symbol: String
    let text: String
}
