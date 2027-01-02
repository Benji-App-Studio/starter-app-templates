import Foundation

/// A build for the App Store without a key. Practice purchases would give the app away there, so the
/// plans stay closed and the page says that the store does not answer.
final class NoPurchaseService: PurchaseService {
    struct NoKey: Error {}

    var supportsDashboardPaywall: Bool { false }

    func configure(onChange: @escaping (Bool) -> Void) {}
    func isEntitled() async throws -> Bool { false }
    func plans() async throws -> [Plan] { throw NoKey() }
    func purchase(_ planID: PlanID) async throws -> PurchaseOutcome { throw NoKey() }
    func restore() async throws -> Bool { throw NoKey() }
}
