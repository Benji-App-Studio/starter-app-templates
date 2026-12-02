import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case weekly
    case yearly
}

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// Shown per period, e.g. "week" or "year".
    let period: String
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free-trial length the mock shows. Real trials come from the store product.
    var trialDays: Int?
}

struct Benefit: Identifiable {
    var id: String { text }
    let symbol: String
    let text: String
    var detail: String?
}

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Your counter is ready"
    /// `{money}` and `{units}` are filled from the onboarding answers.
    static let subheadline = "Each day free adds {money} and {units}."
    /// Over the first four milestones, dated from today.
    static let trailTitle = "Your first four markers"
    static let trailMarkers = 4
    static let benefits: [Benefit] = [
        Benefit(symbol: "timer", text: "A counter that never stops", detail: "Time, money and units, live to the second."),
        Benefit(symbol: "wind", text: "The craving button", detail: "One minute of slow breathing when it hits."),
        Benefit(symbol: "flag", text: "Ten milestones", detail: "From 12 hours to a year, each one marked."),
        Benefit(symbol: "clock.arrow.circlepath", text: "History that survives a slip", detail: "Every attempt kept; nothing is wiped."),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 5.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99),
    ]
    static let defaultPlan: PlanID = .yearly
    /// `{price}` and `{period}` are filled from the selected plan. Used when the plan has no trial.
    static let cta = "Start for {price} a {period}"
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."
}
