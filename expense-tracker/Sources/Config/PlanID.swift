import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case weekly
    case yearly
    /// One-time purchase that unlocks everything for good. The default paywall sells only this.
    case lifetime
}
