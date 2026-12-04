import Foundation

/// One line with a symbol: paywall benefits and the notification pre-prompt.
struct Benefit: Identifiable, Hashable, Sendable {
    let symbol: String
    let text: String

    var id: String { text }
}
