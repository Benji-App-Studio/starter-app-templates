import Foundation

struct Benefit: Identifiable, Sendable {
    var id: String { title }
    let symbol: String
    let tint: Tint
    let title: String
    let text: String
}
