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
    /// `{plan}` is the plan picked from the goal, e.g. "Burn Plan".
    static let headline = "Your {plan} is ready"
    static let subheadline = "\(AppConfig.name) Pro unlocks your full plan. The Classic Seven stays free either way."
    static let benefits: [Benefit] = [
        Benefit(symbol: "list.bullet.rectangle", text: "Your four-week plan, built from your answers"),
        Benefit(symbol: "square.grid.2x2", text: "Every workout: Cardio, Core, Legs, Arms and Quiet"),
        Benefit(symbol: "arrow.triangle.swap", text: "Moves swapped for your wrists, knees or no jumping"),
        Benefit(symbol: "repeat", text: "More rounds, and all the workouts you make"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Renews automatically until you cancel in your App Store settings. Cancel anytime."
}
