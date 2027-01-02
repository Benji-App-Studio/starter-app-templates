import Foundation

/// The practice purchase, used when no RevenueCat key is set. It succeeds after a short pause and is remembered on the
/// phone, so the whole app can be built and shown without products in a store.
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
        return (PaywallConfig.plans + [PaywallConfig.offer]).map { config in
            Plan(
                id: config.id,
                title: config.title,
                displayPrice: config.mockPrice.formatted(.currency(code: currency)),
                price: config.mockPrice,
                months: config.months,
                currencyCode: currency
            )
        }
    }

    func purchase(_ planID: PlanID) async throws -> PurchaseResult {
        try await Task.sleep(for: .milliseconds(800))
        defaults.set(true, forKey: key)
        onChange(true)
        return .active
    }

    func restore() async throws -> Bool {
        try await Task.sleep(for: .milliseconds(800))
        return defaults.bool(forKey: key)
    }

    /// Forgets the practice purchase. Called by the development row in Me.
    func reset() {
        defaults.removeObject(forKey: key)
    }
}
