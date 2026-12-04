import Foundation

/// A result. `headline` is the first-person line on the share card.
struct TestOutcome: Hashable {
    let id: String
    let headline: String
    let detail: String
}
