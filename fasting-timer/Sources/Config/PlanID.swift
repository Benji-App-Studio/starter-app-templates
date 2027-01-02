import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case twelveMonths, threeMonths, oneMonth
    /// 12 months at a lower price, for people with a code.
    case offer
}
