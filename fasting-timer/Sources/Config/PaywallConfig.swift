import Foundation

/// Paywall copy and plans, as in the reference: three plans with a per-week price and a computed
/// "% off" against the monthly plan, an exit wheel, and a one-time 12-month offer.
enum PaywallConfig {
    /// `{target}` and `{date}` come from onboarding.
    static let headline = "Reach your goal of {target} by {date}"
    static let subheadline = "Your plan, unlocked"
    static let benefits: [Benefit] = [
        Benefit(symbol: "timer", text: "Every fasting plan, from 12:12 to 23:1"),
        Benefit(symbol: "fork.knife", text: "Recipes and the full meal log"),
        Benefit(symbol: "chart.line.uptrend.xyaxis", text: "Your full weight history and charts"),
        Benefit(symbol: "checklist", text: "A daily plan built from your answers"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .twelveMonths, packageID: "$rc_annual", title: "12 Months", months: 12, badge: "BEST VALUE", mockPrice: 79.99),
        PlanConfig(id: .threeMonths, packageID: "$rc_three_month", title: "3 Months", months: 3, badge: "MOST POPULAR", mockPrice: 29.99),
        PlanConfig(id: .oneMonth, packageID: "$rc_monthly", title: "1 Month", months: 1, mockPrice: 12.99),
    ]
    /// Shown after the wheel and when an invite code is accepted. Add the package to the same offering.
    static let offer = PlanConfig(id: .offer, packageID: "offer_annual", title: "12 Months", months: 12, badge: "ONE-TIME OFFER", mockPrice: 39.99)
    static let defaultPlan: PlanID = .twelveMonths
    /// How long the one-time offer stays open after it is first shown.
    static let offerHours: Double = 2
    /// The wheel's slices; it always lands on `wheelPrize`, whose label is replaced by the offer's
    /// real saving against the monthly plan.
    static let wheelSlices = ["10%", "25%", "75%", "30%", "50%", "15%"]
    static let wheelPrize = 2
    /// Invite codes accepted on "Got an invite code?". Case doesn't matter.
    static let inviteCodes = ["LEANHOURS", "FRIEND"]
    static let footnote = "Renews automatically until you cancel in your App Store settings. Cancel anytime."
}
