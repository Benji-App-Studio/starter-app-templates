import Foundation

/// Words and plans for Deepflow Pro. The paywall is soft: it is never part of the story, and opens
/// from the shop's banner, the pie pill, the upsell during a break and a locked setting.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let title = "\(AppConfig.name.uppercased()) PRO"
    static let benefits: [ProBenefit] = [
        ProBenefit(icon: "icon-pie", title: "BAKE PIES!", detail: "PIES BUY THE FANCIEST FURNITURE"),
        ProBenefit(icon: "icon-cookie", title: "3X COOKIES", detail: "EVERY FOCUSED MINUTE BAKES THREE"),
        ProBenefit(icon: "icon-decorate", title: "EVERY ROOM PIECE", detail: "LANTERNS, A LEMON TREE, THE SWING"),
        ProBenefit(icon: "icon-settings", title: "STRICT FOCUS", detail: "LEAVE THE APP AND THE BATCH BURNS"),
    ]
    static let choosePlan = "PICK A PLAN"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "MONTHLY", period: "month", mockPrice: 1.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "YEARLY", period: "year", mockPrice: 14.99),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "FOREVER", period: "", mockPrice: 29.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Subscriptions renew until you cancel in your App Store settings. Forever is a one-time purchase."
    /// The card shown during a break, before the full paywall.
    static let upsellTitle = "BAKE MORE WITH PRO"
    static let upsellButton = "GET PRO"
}
