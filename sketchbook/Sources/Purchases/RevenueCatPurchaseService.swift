#if canImport(RevenueCat)
import Foundation
import RevenueCat

/// The only file that talks to RevenueCat. Entitlement `pro`, the default offering,
/// packages `$rc_weekly` and `$rc_annual` with a free trial, and optionally `weekly_direct` and
/// `annual_direct` without one (see `PaywallConfig`).
final class RevenueCatPurchaseService: PurchaseService {
    private let apiKey: String
    private var listener: Task<Void, Never>?

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    var supportsDashboardPaywall: Bool { true }

    func configure(onChange: @escaping (Bool) -> Void) {
        #if DEBUG
        Purchases.logLevel = .warn
        #endif
        Purchases.configure(withAPIKey: apiKey)
        listener = Task {
            for await info in Purchases.shared.customerInfoStream {
                onChange(Self.isEntitled(info))
            }
        }
    }

    func isEntitled() async throws -> Bool {
        Self.isEntitled(try await Purchases.shared.customerInfo())
    }

    func plans() async throws -> [Plan] {
        let offerings = try await Purchases.shared.offerings()
        let packages = offerings.current?.availablePackages ?? []
        return PaywallConfig.plans.compactMap { config in
            guard let package = packages.first(where: { $0.identifier == config.packageID }) else { return nil }
            let product = package.storeProduct
            return Plan(
                id: config.id,
                title: config.title,
                displayPrice: product.localizedPriceString,
                price: product.price,
                period: config.period,
                trialDays: product.introductoryDiscount.flatMap(Self.trialDays),
                currencyCode: product.currencyCode ?? "USD",
                hasDirectOption: packages.contains { $0.identifier == config.directPackageID }
            )
        }
    }

    func purchase(_ planID: PlanID, withTrial: Bool) async throws -> Bool {
        let config = PaywallConfig.plans.first { $0.id == planID }
        let packageID = withTrial ? config?.packageID : (config?.directPackageID ?? config?.packageID)
        let offerings = try await Purchases.shared.offerings()
        guard let package = offerings.current?.availablePackages.first(where: { $0.identifier == packageID }) else {
            throw PurchaseError.missingPackage
        }
        let result = try await Purchases.shared.purchase(package: package)
        if result.userCancelled { return false }
        return Self.isEntitled(result.customerInfo)
    }

    func restore() async throws -> Bool {
        Self.isEntitled(try await Purchases.shared.restorePurchases())
    }

    private static func isEntitled(_ info: CustomerInfo) -> Bool {
        info.entitlements.active[AppConfig.entitlementID] != nil
    }

    private static func trialDays(_ discount: StoreProductDiscount) -> Int? {
        guard discount.paymentMode == .freeTrial else { return nil }
        let period = discount.subscriptionPeriod
        switch period.unit {
        case .day: return period.value
        case .week: return period.value * 7
        case .month: return period.value * 30
        case .year: return period.value * 365
        @unknown default: return nil
        }
    }

    enum PurchaseError: LocalizedError {
        case missingPackage

        var errorDescription: String? {
            "This plan is not available right now. Try again in a moment."
        }
    }
}
#endif
