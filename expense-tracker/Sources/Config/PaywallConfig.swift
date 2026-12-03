import Foundation

/// Everything the paywall says and sells. Out of the box it sells one lifetime unlock; add weekly or
/// yearly `PlanConfig`s (packages `$rc_weekly`, `$rc_annual`) to sell subscriptions instead.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// Small badge over the headline art. Set to nil to hide it. Keep dates out of it.
    static let badge: String? = "Launch offer"
    static let headline = "Unlock all premium features!"
    static let benefits: [Benefit] = [
        Benefit(emoji: "💳", text: "Unlimited accounts"),
        Benefit(emoji: "🔁", text: "Repeating transactions"),
        Benefit(emoji: "📤", text: "Export to CSV"),
        Benefit(emoji: "💝", text: "Every future update included"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "once", mockPrice: 9.99),
    ]
    static let defaultPlan: PlanID = .lifetime
    /// Title of the price card.
    static let priceTitle = "Pay once. No subscription!"
    /// The regular price shown struck through next to the real one, in the plan's currency. Nil hides it.
    static let compareAtPrice: Decimal? = 49.99
    static let footnote = "One payment, yours for good. Charged to your Apple ID."
    /// Shown on the paywall and the social-proof onboarding step.
    static let reviews = SampleReviews.all
}
