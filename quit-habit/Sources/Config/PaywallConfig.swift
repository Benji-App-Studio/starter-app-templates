import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case quarterly
    case annual
    case lifetime
}

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// "quarter", "year", or empty for a one-time purchase.
    let period: String
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free-trial length the mock shows. Real trials come from the store product.
    var trialDays: Int?
    /// A quiet line under the price ("No subscription").
    var note: String?
}

struct Benefit: Identifiable {
    var id: String { text }
    let text: String
}

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}

/// The soft paywall: shown at the end of onboarding and whenever a Premium item is tapped.
/// The benefits list is exactly what Premium unlocks in the app.
enum PaywallConfig {
    static let style: PaywallStyle = .custom
    static let headline = "Unlock \(AppConfig.name)"
    static let subheadline = "Everything you need for every craving, every day."
    static let benefits: [Benefit] = [
        Benefit(text: "All four breathing exercises"),
        Benefit(text: "Check-in history and insights"),
        Benefit(text: "Every Explore article"),
        Benefit(text: "Unlimited challenges and avatar accessories"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .quarterly, packageID: "$rc_three_month", title: "Quarterly", period: "quarter", mockPrice: 14.99),
        PlanConfig(id: .annual, packageID: "$rc_annual", title: "Annually", period: "year", mockPrice: 29.99, trialDays: 3),
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime", period: "", mockPrice: 49.99, note: "No subscription"),
    ]
    static let defaultPlan: PlanID = .annual
    static let trialCTA = "Try free & Subscribe"
    static let cta = "Subscribe"
    static let lifetimeCTA = "Buy once"
    static let notUnlockedTitle = "Premium is not open yet"
    static let restoredMessage = "Your purchase is restored. Every feature is unlocked."
    static let freeVersion = "Continue with the free version"
    static let purchasedTitle = "Congratulations!"
    static let purchasedMessage = "You are a Premium member! Every feature is now unlocked."

    /// What will be charged and when, under the button.
    static func footnote(for plan: Plan?) -> String {
        guard let plan else { return "Cancel anytime." }
        guard !plan.period.isEmpty else { return "One payment. Yours forever." }
        let price = "\(plan.displayPrice) a \(plan.period)"
        if let days = plan.trialDays { return "\(days) days free, then \(price). Cancel anytime." }
        return "\(price). Renews until you cancel."
    }

    static func config(for id: PlanID) -> PlanConfig? {
        plans.first { $0.id == id }
    }
}
