import Foundation

enum PlanID: String, CaseIterable, Sendable {
    /// One payment, no renewal.
    case lifetime
    /// Yearly with a free trial: offered when the trial switch is on.
    case yearlyTrial
    /// The same yearly price with no trial: offered when the trial switch is off.
    case yearly
}
