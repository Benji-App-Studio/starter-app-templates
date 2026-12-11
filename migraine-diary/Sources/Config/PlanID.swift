import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case monthly
    case yearly
    /// The yearly plan that starts with a free week.
    case yearlyTrial
}
