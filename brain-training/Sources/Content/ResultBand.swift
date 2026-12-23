import Foundation

/// What a score range means, written plainly and without diagnosis.
struct ResultBand: Hashable, Sendable {
    /// Lowest score in the band (inclusive).
    let from: Int
    let title: String
    let detail: String
}
