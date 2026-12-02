import Foundation

struct TagOption: Identifiable, Hashable, Sendable {
    /// Stored as-is on the check-in; renaming one splits its history in Trends.
    let label: String
    /// SF Symbol shown on the chip.
    let symbol: String

    var id: String { label }
}
