import Foundation

struct Benefit: Identifiable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}
