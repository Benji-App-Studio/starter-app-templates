import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case weekly
    case yearly
}

/// The introductory offer the mock purchase shows. Real offers come from the store product.
struct IntroConfig: Sendable {
    let days: Int
    /// 0 is a free trial; anything else is paid once, up front.
    let mockPrice: Decimal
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
    var intro: IntroConfig?
}

/// A short review shown on the paywall.
struct PaywallReview: Sendable {
    let text: String
    let author: String
}

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}

/// The paywall follows the reference: "design your trial", two trial choices, one button.
/// It is soft: the X closes it and the free pages and brushes stay usable.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Design your trial"
    static let subheadline = "Start your coloring journey: pick the trial that suits you best."

    /// Shown between the laurels. These are facts about the app, counted from the library.
    static var laurelTop: String { "\(Library.pages.count) pages" }
    static let laurelBottom = "to color"
    /// The right-hand proof block. Replace with your own rating count once the app is live.
    static var proofNumber: String { "\(BrushKind.allCases.count) brushes" }
    static var proofCaption: String { "\(PaletteConfig.palettes.count) palettes" }

    /// A placeholder until you have a real review to quote. It is labelled as a sample on screen.
    static let review = PaywallReview(
        text: "I color a page most evenings. The fills stay inside the lines and the brushes feel like real markers.",
        author: "Sample review"
    )

    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99,
                   intro: IntroConfig(days: 7, mockPrice: 0)),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99,
                   intro: IntroConfig(days: 30, mockPrice: 3.99)),
    ]
    static let defaultPlan: PlanID = .weekly
    static let freeNote = "No payment due now"
    static let cancelNote = "Cancel anytime"

    /// The trial reminder is a local notification, this many days before billing begins.
    static let reminderLeadDays = 2
}
