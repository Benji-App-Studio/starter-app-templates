import Foundation

/// An achievement on Me. `isEarned` is worked out from what is stored on the phone.
struct Badge: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    /// The painted medal; the symbol is the fallback.
    var medal: String?
    let tint: Tint
}
