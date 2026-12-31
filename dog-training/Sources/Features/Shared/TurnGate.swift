import Foundation

/// Lets one tap through for each page. The next page's button lies in the same place, so the second half
/// of a double tap would answer a question nobody has read yet.
struct TurnGate {
    private var last: ContinuousClock.Instant?

    mutating func opens() -> Bool {
        let now = ContinuousClock.now
        if let last, now - last < .milliseconds(400) { return false }
        last = now
        return true
    }
}
