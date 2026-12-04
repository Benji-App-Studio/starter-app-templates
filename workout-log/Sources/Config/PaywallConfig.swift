import Foundation

/// The paywall copy and plans. The yearly plan carries a free trial; the weekly one does not. Real
/// prices and the real trial come from App Store Connect through the store; `mockPrice` and
/// `trialDays` here only drive the mock purchase when no RevenueCat key is set.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", period: "week", mockPrice: 2.49),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
    ]
    static let defaultPlan: PlanID = .yearly
    /// The two choices on the trial reminder page, in days before the trial ends.
    static let reminderChoices = [2, 3]
    /// UserDefaults key holding the length of the trial the last purchase started (0 when none), so
    /// the Pro tour can say "Your 7-day trial has started" only when one did.
    static let trialStartedKey = "paywall.trialStartedDays"

    /// Page one reads "We give you [7 days free] so you can get ranked", the middle part highlighted.
    static let offerLead = "We give you"
    static func offerHighlight(trialDays: Int) -> String { "\(trialDays) days free" }
    static let offerTail = "so you can get ranked"
    /// Page one when no plan has a trial.
    static let offerNoTrial = "Unlock every rank with \(AppConfig.name) Pro"
    static let offerButton = "Try for free"
    static let offerButtonNoTrial = "See plans"

    static let reminderTitle = "We'll remind you before your trial ends"
    static let reminderQuestion = "When works best?"
    static let reminderButton = "Save reminder"

    static func planHeadline(trialDays: Int?) -> String {
        guard let trialDays else { return "Start getting stronger today with \(AppConfig.name) Pro" }
        return "Start getting stronger today with your free \(trialDays)-day trial"
    }

    /// The primary button on the plan page.
    static func cta(trialDays: Int?) -> String {
        guard let trialDays else { return "Continue" }
        return trialDays == 7 ? "Start my free week" : "Start my \(trialDays)-day trial"
    }

    /// The line above the button: the renewal terms, read off the store's price.
    static func terms(price: String, period: String, trialDays: Int?) -> String {
        guard let trialDays else { return "\(price) a \(period). Renews automatically, cancel anytime." }
        return "Free for \(trialDays) days, then \(price) a \(period). Cancel anytime."
    }
}
