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
    static let headline = "Keep the whole nest in one place"
    static let subheadline = "Feeds, sleep, diapers and your own recovery, kept privately on this phone."
    static let benefits: [Benefit] = [
        Benefit(symbol: "drop", text: "Unlimited feeds, sleep and diaper logs"),
        Benefit(symbol: "person.2", text: "Every child, plus your postpartum tracking"),
        Benefit(symbol: "bell", text: "Reminders for feeds, naps and pumping"),
        Benefit(symbol: "chart.bar", text: "Trends, history and growth"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."
}
