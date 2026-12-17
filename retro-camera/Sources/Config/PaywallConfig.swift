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
    static let headline = "Develop everything"
    static let subheadline = "Every film, light leak, border and mix, and your own saved looks."
    static let benefits: [Benefit] = [
        Benefit(symbol: "film.stack", text: "All 12 films and the four cameras"),
        Benefit(symbol: "sun.haze", text: "Light leaks, flare, dust and scratches"),
        Benefit(symbol: "photo.artframe", text: "Film strip border and saved mixes"),
    ]
    /// The weekly plan carries the free trial, like the reference; the yearly plan has none.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 6.99, trialDays: 3),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99),
    ]
    static let defaultPlan: PlanID = .weekly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."

    /// The first step of the paywall chain after onboarding.
    static let offerTitle = "Try the whole darkroom, free"
    static let offerBody = "Every film and tool, free for the trial. Nothing to pay today."
    static let reminderTitle = "Set a reminder before your free trial ends"
    static let reminderBody = "One notification the day before you would be charged. Cancel any time before then."
}
