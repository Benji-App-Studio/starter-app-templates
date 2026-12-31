import Foundation

struct Benefit: Identifiable {
    var id: String { text }
    /// A drawing in the asset catalog.
    let art: String
    let text: String
}
