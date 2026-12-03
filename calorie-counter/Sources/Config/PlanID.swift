import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case yearly
    case family
    case monthly
    /// The yearly plan at the wheel's discount.
    case offer
}
