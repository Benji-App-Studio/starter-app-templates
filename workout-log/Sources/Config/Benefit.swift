import Foundation

/// One benefit line: a symbol, a title and a detail (the onboarding benefits page).
struct Benefit: Identifiable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}
