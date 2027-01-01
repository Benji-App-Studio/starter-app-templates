import Foundation

/// Plans, prices and the words of the price page. Mock prices apply only without a RevenueCat key; real
/// prices come from the store. Create one product for each `packageID` in App Store Connect and add all
/// of them to the default offering.
enum PaywallConfig {
    static let title = "More from Berry"
    static let detail = "The donut, your meals, water and weight are free. Premium adds the coach."

    /// What Premium opens. Each line is a real part of the app.
    static let benefits: [(symbol: String, title: String, detail: String)] = [
        ("book.fill", "\(Lesson.all.count) short lessons", "Hunger, habits, sleep: one a day, two minutes each"),
        ("fork.knife", "\(Recipe.all.count) recipes", "Steps, amounts, and one tap to log a plate"),
        ("calendar", "Your week", "What you ate most, your steady days, what to try next"),
        ("drop.fill", "Fibre, sugars, fat and salt", "For each food and for the whole day"),
    ]

    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", months: 12, mockPrice: 83.99),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", months: 1, mockPrice: 14.99),
        PlanConfig(id: .family, packageID: "family_annual", title: "Family, yearly", period: "year", months: 12, mockPrice: 119.99,
                   detail: "up to 6 people"),
        PlanConfig(id: .offer, packageID: "offer_annual", title: "Yearly, welcome price", period: "year", months: 12, mockPrice: 20.99),
    ]

    static func config(_ id: PlanID) -> PlanConfig? {
        plans.first { $0.id == id }
    }
}
