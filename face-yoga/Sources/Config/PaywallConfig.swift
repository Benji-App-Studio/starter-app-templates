import Foundation

/// Paywall copy and plans, as in the reference: two plans side by side, each with a free trial,
/// the longer one with its per-week price and a computed saving.
enum PaywallConfig {
    static let headline = "Unlock All Features"
    static let benefits: [Benefit] = [
        Benefit(symbol: "heart.fill", icon: "ic-face-yoga", tint: .blush, title: "Every routine", text: "all 7 days, every course, gua sha"),
        Benefit(symbol: "list.clipboard.fill", icon: Art.plan, tint: .peach, title: "Personal plan", text: "built around your focus areas"),
        Benefit(symbol: "camera.fill", icon: "badge-first-photo", tint: .sage, title: "Track your progress", text: "photos and a diary, on your phone"),
    ]
    static let plansTitle = "Choose your free trial plan"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "1 Week", weeks: 1, period: "per week", mockPrice: 9.99, trialDays: 3),
        PlanConfig(id: .threeMonths, packageID: "$rc_three_month", title: "3 Months", weeks: 13, period: "every 3 months", mockPrice: 49.99, trialDays: 3),
    ]
    static let defaultPlan: PlanID = .weekly
    static let noPaymentNow = "No payment now"
    static let trialButton = "Try It Free"
    static let button = "Continue"
    static let preparing = "Your plan is being prepared…"
    static let subscribedTitle = "Subscribed Successfully"
    static let subscribedText = "Thank you for subscribing to \(AppConfig.name) PRO!"
}
