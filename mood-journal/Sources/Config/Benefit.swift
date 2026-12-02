import Foundation

struct Benefit: Identifiable, Sendable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}
