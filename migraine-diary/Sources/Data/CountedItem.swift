import Foundation

/// A name and how many times it came up, for ranked lists and bar charts.
struct CountedItem: Identifiable, Hashable {
    let name: String
    let symbol: String
    let count: Int

    var id: String { name }
}
