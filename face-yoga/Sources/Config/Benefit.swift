import Foundation

struct Benefit: Identifiable, Sendable {
    var id: String { title }
    let symbol: String
    /// A painted icon drawn instead of the symbol.
    var icon: String?
    let tint: Tint
    let title: String
    let text: String
}
