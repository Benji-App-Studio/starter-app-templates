import Foundation

struct Benefit: Identifiable {
    var id: String { text }
    let symbol: String
    /// One line; keep it short enough to fit a phone's width.
    let text: String
}
