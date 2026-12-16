import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case weekly
    case yearly
}

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering. This product carries the free trial.
    let packageID: String
    /// Optional package for the same plan with no trial. When every plan has one, the paywall shows
    /// the "free access" switch; turning it off buys this package instead.
    var directPackageID: String?
    let title: String
    /// Shown per period, e.g. "week" or "year".
    let period: String
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free-trial length the mock shows. Real trials come from the store product.
    var trialDays: Int?
    /// Small tag over the card, e.g. "Most popular".
    var badge: String?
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
    static let headline = "Get the full \(AppConfig.name) studio"
    static let subheadline = "Every tool, every workbook, as many journals as you can fill."
    /// The heading over the benefits, which sit under the plans.
    static let benefitsTitle = "What Pro adds"
    static let benefits: [Benefit] = [
        Benefit(symbol: "books.vertical", text: "Unlimited journals"),
        Benefit(symbol: "paintbrush.pointed", text: "Watercolour, crayon and the cut tool"),
        Benefit(symbol: "photo.on.rectangle", text: "Photos on your pages"),
        Benefit(symbol: "eyedropper.halffull", text: "Mix and save your own colours"),
        Benefit(symbol: "lock.rectangle.stack", text: "Private journals and every workbook"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", directPackageID: "weekly_direct", title: "Weekly", period: "week",
                   mockPrice: 9.99, trialDays: 7, badge: "Most popular"),
        PlanConfig(id: .yearly, packageID: "$rc_annual", directPackageID: "annual_direct", title: "Yearly", period: "year",
                   mockPrice: 99.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .weekly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."
    static let successTitle = "You're all set"
    static let successMessage = "Every tool is now yours."
}
