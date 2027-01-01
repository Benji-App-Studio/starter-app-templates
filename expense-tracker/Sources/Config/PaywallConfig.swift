import Foundation

/// Everything the price page says and sells. Out of the box it sells one lifetime unlock; add weekly or
/// yearly `PlanConfig`s (packages `$rc_weekly`, `$rc_annual`) to sell subscriptions instead.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// What Premium adds: the three cards in the envelope. Each one is something the app does today.
    static let benefits: [Benefit] = [
        Benefit(feature: .accounts, symbol: "building.columns", title: "Accounts without a limit", colorIndex: 5),
        Benefit(feature: .repeating, symbol: "repeat", title: "Entries that repeat", colorIndex: 3),
        Benefit(feature: .csv, symbol: "tablecells", title: "Export to CSV", colorIndex: 1),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "once", mockPrice: 9.99),
    ]
    static let defaultPlan: PlanID = .lifetime

    struct Benefit: Identifiable {
        let feature: PremiumFeature
        let symbol: String
        let title: String
        let colorIndex: Int
        var id: String { feature.rawValue }
    }
}
