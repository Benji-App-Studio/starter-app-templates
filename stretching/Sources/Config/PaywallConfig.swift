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
    static let footnote = "Renews automatically until you cancel in your App Store settings. Cancel anytime."
    /// The trial timeline shown before the plans, in order.
    static let timeline: [TrialMilestone] = [
        TrialMilestone(symbol: "lock.open.fill", title: "Today", detail: "Every class and program opens. Start your first class."),
        TrialMilestone(symbol: "bell.fill", title: "Day 5", detail: "See how it feels. You can cancel in your App Store settings at any time."),
        TrialMilestone(symbol: "star.fill", title: "Day 7", detail: "Your subscription starts. Cancel before then and you pay nothing."),
    ]
}
