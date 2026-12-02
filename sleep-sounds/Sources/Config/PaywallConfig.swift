import Foundation

enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let headline = "Your night mix is ready"
    /// Follows the mix and its fade-out on the paywall.
    static let subheadline = "Free for your first seven nights."
    static let benefits: [Benefit] = [
        Benefit(symbol: "slider.horizontal.3", title: "Mix any sounds together", body: "Eight loops, each at its own level."),
        Benefit(symbol: "timer", title: "A timer that fades out", body: "Falls silent on its own once you are asleep."),
        Benefit(symbol: "bookmark", title: "Save the mixes that work", body: "One tap to start the same night again."),
        Benefit(symbol: "bed.double", title: "A simple sleep log", body: "How long you listened, how the night went."),
    ]
    /// Yearly first: it is the default and the one most people pick.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7, badge: "Best value"),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 4.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static func trialCTA(days: Int) -> String { "Start my \(days)-day free trial" }
    static let cta = "Continue"
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
}
