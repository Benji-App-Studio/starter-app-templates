import Foundation

/// Two figures that are fair to compare, with the words that say what they are.
struct PeriodComparison {
    let title: String
    let nowLabel: String
    let beforeLabel: String
    let now: Double
    let before: Double

    var change: Double? {
        before > 0 ? (now - before) / before : nil
    }
}
