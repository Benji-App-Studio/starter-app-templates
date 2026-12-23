#if canImport(RevenueCat)
import Foundation
import RevenueCat

/// The only file that talks to RevenueCat. Entitlement `pro`, the default offering,
/// packages `$rc_weekly` and `$rc_annual` (see `PaywallConfig`).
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
            let intro = product.introductoryDiscount
            return Plan(
                id: config.id,
                title: config.title,
                displayPrice: product.localizedPriceString,
                price: product.price,
                period: config.period,
                introDays: intro.map(Self.days),
                introPrice: intro.map(Self.totalPrice),
                currencyCode: product.currencyCode ?? "USD"
            )
        }
    }

    func purchase(_ planID: PlanID) async throws -> Bool {
        let config = PaywallConfig.plans.first { $0.id == planID }
        let offerings = try await Purchases.shared.offerings()
        guard let package = offerings.current?.availablePackages.first(where: { $0.identifier == config?.packageID }) else {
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

    /// How long the introductory offer runs.
    private static func days(_ discount: StoreProductDiscount) -> Int {
        let period = discount.subscriptionPeriod
        let unit = switch period.unit {
        case .day: 1
        case .week: 7
        case .month: 30
        case .year: 365
        @unknown default: 1
        }
        return period.value * unit * max(discount.numberOfPeriods, 1)
    }

    /// What the introductory offer costs over its whole length.
    private static func totalPrice(_ discount: StoreProductDiscount) -> Decimal {
        switch discount.paymentMode {
        case .freeTrial: 0
        case .payUpFront: discount.price
        case .payAsYouGo: discount.price * Decimal(max(discount.numberOfPeriods, 1))
        @unknown default: discount.price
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
