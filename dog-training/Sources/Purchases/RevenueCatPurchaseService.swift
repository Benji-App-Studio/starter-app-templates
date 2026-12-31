#if canImport(RevenueCat)
import Foundation
import RevenueCat

/// The only file that talks to RevenueCat. Entitlement `pro`, the current offering, packages
/// `$rc_weekly`, `$rc_three_month`, `$rc_six_month` and `$rc_annual` (see `PaywallConfig`).
final class RevenueCatPurchaseService: PurchaseService {
    private let apiKey: String
    private var listener: Task<Void, Never>?

    init(apiKey: String) {
        self.apiKey = apiKey
    }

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
        // Someone who had the trial before pays at once, so they are not promised one.
        let eligibility = await Purchases.shared.checkTrialOrIntroDiscountEligibility(packages: packages)
        return PaywallConfig.plans.compactMap { config in
            guard let package = packages.first(where: { $0.identifier == config.packageID }) else { return nil }
            let product = package.storeProduct
            return Plan(
                id: config.id,
                title: config.title,
                displayPrice: product.localizedPriceString,
                price: product.price,
                days: config.days,
                badge: config.badge,
                currencyCode: product.currencyCode ?? "USD",
                trialDays: eligibility[package]?.status.isEligible == true ? Self.trialDays(product.introductoryDiscount) : 0
            )
        }
    }

    func purchase(_ planID: PlanID) async throws -> PurchaseOutcome {
        let config = PaywallConfig.plans.first { $0.id == planID }
        let offerings = try await Purchases.shared.offerings()
        guard let package = offerings.current?.availablePackages.first(where: { $0.identifier == config?.packageID }) else {
            throw PurchaseError.missingPackage
        }
        do {
            let result = try await Purchases.shared.purchase(package: package)
            if result.userCancelled { return .cancelled }
            return Self.isEntitled(result.customerInfo) ? .purchased : .notActive
        } catch ErrorCode.paymentPendingError {
            return .pending
        }
    }

    func restore() async throws -> Bool {
        Self.isEntitled(try await Purchases.shared.restorePurchases())
    }

    /// Free days in the store's introductory offer, 0 when the offer is paid or missing.
    private static func trialDays(_ discount: StoreProductDiscount?) -> Int {
        guard let discount, discount.paymentMode == .freeTrial else { return 0 }
        let period = discount.subscriptionPeriod
        let unitDays = switch period.unit {
        case .day: 1
        case .week: 7
        case .month: 30
        case .year: 365
        }
        return period.value * unitDays * discount.numberOfPeriods
    }

    private static func isEntitled(_ info: CustomerInfo) -> Bool {
        info.entitlements.active[AppConfig.entitlementID] != nil
    }

    enum PurchaseError: LocalizedError {
        case missingPackage

        var errorDescription: String? {
            "This plan is not available right now. Try again in a moment."
        }
    }
}
#endif
