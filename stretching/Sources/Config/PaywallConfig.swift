import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case monthly
    case yearly
}

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// Shown per period, e.g. "month" or "year".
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

/// The words and plans on the paywall. The paywall is soft: its X opens the app on the free classes.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    /// `{program}` is the program picked from the onboarding answers, e.g. "Hip Mobility".
    static let headline = "Unlock your {program} program"
    static let subheadline = "\(AppConfig.name) Pro opens every class and program. The free classes stay free either way."
    static let benefits: [Benefit] = [
        // Only what the plan opens: filters, photos and achievements are free, so they are not here.
        Benefit(symbol: "calendar", text: "Every program, day by day, at your level"),
        Benefit(symbol: "figure.flexibility", text: "All \(Catalog.classes.count) classes, not only the free ones"),
        Benefit(symbol: "flame", text: "The 30 Days of Splits challenge"),
        Benefit(symbol: "moon.stars", text: "Programs for your back, your posture and better sleep"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 79.99, trialDays: 7),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 9.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Renews by itself until you cancel in your App Store settings."
    /// The free days as the paywall shows them. The number of days and the price come from the store.
    static func timeline(days: Int, price: String, period: String) -> [TrialMilestone] {
        [
            TrialMilestone(daysFromNow: 0, detail: "Everything opens."),
            TrialMilestone(daysFromNow: max(1, days - 2), detail: "Still time to cancel."),
            TrialMilestone(daysFromNow: days, detail: "\(price) for the \(period) starts."),
        ].filter { $0.daysFromNow == 0 || $0.daysFromNow == days || days > 3 }
    }
}
