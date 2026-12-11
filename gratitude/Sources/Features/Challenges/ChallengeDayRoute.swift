import Foundation

/// A day page to push: which challenge and which day (1-based).
struct ChallengeDayRoute: Hashable {
    let challengeID: String
    let day: Int
}
