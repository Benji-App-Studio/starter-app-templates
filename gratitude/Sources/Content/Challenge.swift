import Foundation

/// A bundled multi-day challenge. One day unlocks per calendar day.
struct Challenge: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    /// Illustration in the asset catalog.
    let art: String
    /// One sentence under the title on the detail page.
    let summary: String
    /// Three short "what you get" lines with SF Symbol names.
    let highlights: [ChallengeHighlight]
    let days: [ChallengeDay]
    var isFree = false
}
