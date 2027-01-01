import SwiftUI

/// Paywall copy and plans. Prices here are only for the mock purchase; real prices come from the store.
///
/// RevenueCat setup: entitlement `pro`; in the default offering, `$rc_lifetime` (non-consumable),
/// `$rc_annual` (yearly, with a 7-day free trial as its introductory offer).
enum PaywallConfig {
    /// `.custom` shows the built-in paywall even with a RevenueCat key; `.revenueCat` shows the one
    /// designed in the RevenueCat dashboard when a key is set.
    static let style: PaywallStyle = .custom
    static let plans: [PlanConfig] = [
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime access", mockPrice: 24.99),
        PlanConfig(id: .yearlyTrial, packageID: "$rc_annual", title: "Yearly", mockPrice: 9.99, trialDays: 7),
    ]
    /// What Pro adds, for the plans page and for Me.
    static let features = [
        "16 more drinks",
        "All 20 friends",
        "Four ten-day challenges",
        "Your own drinks, and all 20 letters",
    ]
}
