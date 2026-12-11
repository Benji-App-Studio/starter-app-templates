import Foundation

/// Plans, words and the offer. No plan has a free trial: the paywall is soft (it can be closed),
/// and closing it opens the one-time special offer.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Your plan is ready"
    static let subheadline = "Pick how long you want to train. No trial, no surprises: cancel anytime."
    /// The plan cards on the main paywall, in order.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "1 Month", period: "month", days: 30, mockPrice: 9.99),
        PlanConfig(id: .halfYear, packageID: "$rc_six_month", title: "6 Months", period: "6 months", days: 182,
                   mockPrice: 19.99, badge: "Most popular"),
    ]
    /// The plan the special offer sells.
    static let offerPlan = PlanConfig(id: .yearlyOffer, packageID: "yearly_offer", title: "Yearly Premium",
                                      period: "year", days: 365, mockPrice: 23.99)
    static let allPlans = plans + [offerPlan]
    static let defaultPlan: PlanID = .halfYear
    static let footnote = "Renews automatically each period until you cancel. Cancel anytime in Settings. Payment is charged to your Apple ID."
}
