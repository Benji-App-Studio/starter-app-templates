import Foundation

/// The two-page paywall after onboarding (and the one locked sounds open). Copy and plans live here.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom

    // Page one: pick a plan.
    static func trialHeadline(days: Int) -> String { "Try \(days) days free" }
    static let planHeadline = "Every sound, every night"
    static let planSubheadline = "Slow, quiet nights with the whole library and as many mixes as you like."
    static let trialReassurance = "Cancel anytime during the trial"
    static let reassurance = "Cancel anytime in your App Store settings"

    // Page two: what is included.
    static let benefits: [Benefit] = [
        Benefit(symbol: "checkmark", title: "All 27 sounds", body: "Rain, waves, fire, fans, noise and tones, each at its own level."),
        Benefit(symbol: "checkmark", title: "Mixes made for tonight", body: "Ready-made mixes, and as many of your own as you like."),
        Benefit(symbol: "checkmark", title: "A timer that fades out", body: "The room goes quiet on its own once you are asleep."),
        Benefit(symbol: "checkmark", title: "Your nights at a glance", body: "How long you listened, how you slept, your goal."),
    ]

    /// Yearly first: it is the default and the one most people pick.
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 39.99, trialDays: 7, badge: "Best value"),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 7.99),
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static func trialCTA(days: Int) -> String { "Start my \(days)-day free trial" }
    static let cta = "Continue"
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."
    static let allSet = "You're all set. Sleep well."
}
