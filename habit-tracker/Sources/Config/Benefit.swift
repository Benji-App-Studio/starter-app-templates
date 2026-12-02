import Foundation

struct Benefit: Identifiable {
    var id: String { text }
    /// SF Symbol name.
    let symbol: String
    let text: String
}
