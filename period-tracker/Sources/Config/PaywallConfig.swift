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

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}

/// The paywall follows the reference: one offer with a free trial, a close X (soft), reviews and
/// two proof points at the top, and "No payment now" under the button.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// The single offer the paywall shows.
    static let offerPlan: PlanID = .yearly
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7),
    ]
    /// Sample reviews in our own words; replace with real App Store reviews once you have them.
    static let reviews: [(name: String, text: String)] = [
        ("Maya", "Finally a period app that feels calm. The predictions have been spot on for three months."),
        ("Lena", "I love that everything stays on my phone. Posy makes logging feel less like a chore."),
        ("Ruth", "The cramp routine and the reminders before my period have honestly changed my week."),
    ]
    /// The two proof points under the reviews.
    static let proofPoints: [(value: String, label: String)] = [
        ("100%", "On your phone"),
        ("0", "Accounts needed"),
    ]
    static let trialSubline = "Only for new members"
    static let ctaTitle = "Let's start"
    static let ctaSubtitle = "No payment now"
    static let footnote = "Cancel anytime in Settings at least a day before the trial ends."
}
