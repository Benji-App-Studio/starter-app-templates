import Foundation

/// Used when no RevenueCat key is set. Purchases succeed after a short pause and the entitlement is
/// remembered on the device, so the whole app can be built and demoed without store products.
final class MockPurchaseService: PurchaseService {
    private let defaults = UserDefaults.standard
    private let key = "mock.entitled"
    private var onChange: (Bool) -> Void = { _ in }

    var supportsDashboardPaywall: Bool { false }

    func configure(onChange: @escaping (Bool) -> Void) {
        self.onChange = onChange
    }

    func isEntitled() async throws -> Bool {
        defaults.bool(forKey: key)
    }

    func plans() async throws -> [Plan] {
        let currency = Locale.current.currency?.identifier ?? "USD"
        return PaywallConfig.plans.map { config in
            Plan(
                id: config.id,
                title: config.title,
                displayPrice: config.mockPrice.formatted(.currency(code: currency)),
                price: config.mockPrice,
                period: config.period,
                trialDays: config.trialDays,
                currencyCode: currency,
                hasDirectOption: config.directPackageID != nil
            )
        }
    }

    func purchase(_ planID: PlanID, withTrial: Bool) async throws -> Bool {
        try await Task.sleep(for: .milliseconds(800))
        defaults.set(true, forKey: key)
        onChange(true)
        return true
    }

    func restore() async throws -> Bool {
        try await Task.sleep(for: .milliseconds(800))
        return defaults.bool(forKey: key)
    }

    /// Clears the mock subscription. Called by "Reset app" in Settings.
    func reset() {
        defaults.removeObject(forKey: key)
    }
}
