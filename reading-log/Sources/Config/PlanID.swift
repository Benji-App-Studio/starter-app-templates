import Foundation

nonisolated enum PlanID: String, CaseIterable, Sendable {
    case monthly, yearly, lifetime
    /// The one-time offer shown once after the paywall is closed: the yearly plan at half price.
    case offer
}
