import Foundation

/// Paywall copy and plans, as in the reference: two plans side by side, each with a free trial,
/// the longer one with its per-week price and a computed saving.
enum PaywallConfig {
    static let headline = "Unlock All Features"
    static let benefits: [Benefit] = [
        Benefit(symbol: "heart.fill", tint: .blush, title: "Every routine", text: "all seven days, every course and gua sha"),
        Benefit(symbol: "list.clipboard.fill", tint: .peach, title: "Personal plan", text: "ordered around your focus areas and your goal"),
        Benefit(symbol: "camera.fill", tint: .sage, title: "Track your progress", text: "with photos and a skin diary kept on your phone"),
    ]
    static let plansTitle = "Choose your free trial plan"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "1 Week", weeks: 1, period: "week", mockPrice: 9.99, trialDays: 3),
        PlanConfig(id: .threeMonths, packageID: "$rc_three_month", title: "3 Months", weeks: 13, period: "3 months", mockPrice: 49.99, trialDays: 3),
    ]
    static let defaultPlan: PlanID = .weekly
    static let noPaymentNow = "No payment now"
    static let trialButton = "Try It Free"
    static let button = "Continue"
    static let preparing = "Your plan is being prepared…"
    static let subscribedTitle = "Subscribed Successfully"
    static let subscribedText = "Thank you for subscribing to \(AppConfig.name) PRO!"
}
