import Foundation

/// One stop on the free-trial timeline: Today, Day 5, Day 7.
struct TrialMilestone: Identifiable, Sendable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
}
