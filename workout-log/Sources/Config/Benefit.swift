import Foundation

/// One line of the paywall's benefit table.
struct Benefit: Identifiable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}
