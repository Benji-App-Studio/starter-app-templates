import Foundation

/// A slice of the score range, as a share of the highest possible total (0…1).
struct TestBand: Hashable {
    let upTo: Double
    let outcomeID: String
}
