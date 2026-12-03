import Foundation

/// Plans, prices and paywall copy. Mock prices apply only without a RevenueCat key; real prices come
/// from the store. The offer package is the yearly plan with the wheel's discount: create it in
/// App Store Connect (an introductory or separate product) and add it to the default offering.
enum PaywallConfig {
    static let headline = "Begin your"
    static let headlineSerif = "\(AppConfig.name) journey!"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly plan", period: "year", months: 12,
                   mockPrice: 83.99, badge: "Best value"),
        PlanConfig(id: .family, packageID: "family_annual", title: "Family plan", period: "year", months: 12,
                   mockPrice: 119.99),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "1 month", period: "month", months: 1,
                   mockPrice: 14.99, onMainPaywall: false),
        PlanConfig(id: .offer, packageID: "offer_annual", title: "Yearly plan", period: "year", months: 12,
                   mockPrice: 20.99, onMainPaywall: false),
    ]
    static let defaultPlan: PlanID = .yearly
    /// The discount the wheel lands on. The offer screen computes the real figure from prices when it can.
    static let wheelDiscount = 75
    /// Show the "Cancel any time" reassurance before the paywall.
    static let showsGuarantee = true
    static let footnote = "Cancel any time in your App Store settings. Payment is charged to your Apple ID."

    static func config(_ id: PlanID) -> PlanConfig? {
        plans.first { $0.id == id }
    }
}
