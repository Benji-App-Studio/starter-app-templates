import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case twelveMonths, threeMonths, oneMonth
    /// The one-time offer after the wheel (and with an invite code): 12 months at a lower price.
    case offer
}
