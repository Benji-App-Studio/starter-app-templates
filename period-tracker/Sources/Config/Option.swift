import Foundation

/// One choice in a list: an id that is stored, a title that is shown, an optional SF Symbol.
struct Option: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var symbol: String?
}
