import Foundation

/// Paywall copy and plans. Prices here are only for the mock purchase; real prices come from the store.
///
/// RevenueCat setup: entitlement `pro`; in the default offering, `$rc_lifetime` (non-consumable),
/// `$rc_annual` (yearly with a 7-day free trial) and `annual_no_trial` (the same yearly price with
/// no trial, in the same subscription group). If `annual_no_trial` is missing, the trial switch is
/// hidden and the yearly plan always starts with its trial.
enum PaywallConfig {
    /// `.custom` shows the built-in paywall even with a RevenueCat key; `.revenueCat` shows the one
    /// designed in the RevenueCat dashboard when a key is set.
    static let style: PaywallStyle = .custom
    static let headline = "Become a hydration hero!"
    /// The lines that take turns above the headline.
    static let highlights = [
        "Track 20 drinks, not just water",
        "Collect all 20 characters",
        "Take on 4 ten-day challenges",
        "Read every hydration tip",
        "Create and edit your own drinks",
    ]
    /// The yearly card shows its price struck through at this much higher, with a badge.
    static let yearlySavingPercent = 40
    static let yearlyBadge = "SAVE \(yearlySavingPercent)%"

    static let plans: [PlanConfig] = [
        PlanConfig(id: .lifetime, packageID: "$rc_lifetime", title: "Lifetime, pay once", mockPrice: 24.99),
        PlanConfig(id: .yearlyTrial, packageID: "$rc_annual", title: "Save on yearly", mockPrice: 9.99, trialDays: 7),
        PlanConfig(id: .yearly, packageID: "annual_no_trial", title: "Save on yearly", mockPrice: 9.99),
    ]
    static let footnote = "Cancel anytime in your App Store settings. Payment is charged to your Apple ID."

    /// What Pro unlocks, for the subscription screen in Settings.
    static let features: [ChallengeBenefit] = [
        ChallengeBenefit(symbol: "cup.and.saucer", title: "20 drinks", text: "Tea, coffee, juice, milk and more, each counted by how much it hydrates."),
        ChallengeBenefit(symbol: "pawprint", title: "20 characters", text: "Collect a new friend every day you reach your goal."),
        ChallengeBenefit(symbol: "flag.checkered", title: "4 challenges", text: "Ten-day challenges with their own characters to win."),
        ChallengeBenefit(symbol: "lightbulb", title: "All 20 tips", text: "Short illustrated stories about drinking well."),
        ChallengeBenefit(symbol: "slider.horizontal.3", title: "Your own drinks", text: "Create drinks with their own size, cup and colour."),
    ]
}
