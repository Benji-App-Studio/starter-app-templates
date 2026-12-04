import Foundation

/// The values goals are measured against, gathered once per render.
nonisolated struct ProgressSnapshot: Equatable, Sendable {
    var days: Double = 0
    var money: Double = 0
    var units: Double = 0
    var hours: Double = 0
    var cravings = 0
    var checkIns = 0
    var breaths = 0
    var articles = 0
    var trophies = 0

    func value(for metric: GoalMetric) -> Double {
        switch metric {
        case .days: days
        case .money: money
        case .units: units
        case .hours: hours
        case .cravings: Double(cravings)
        case .checkIns: Double(checkIns)
        case .breaths: Double(breaths)
        case .articles: Double(articles)
        case .trophies: Double(trophies)
        }
    }
}
