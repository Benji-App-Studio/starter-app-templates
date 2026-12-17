import Foundation

/// Paywall copy and plans, following the reference: a "try Pro for free" page, a trial-reminder
/// page, then the offer with a weekly free trial and other plans one tap away. Soft: the X opens
/// the app.
enum PaywallConfig {
    /// "Want to unlock your brain's full potential? Try Pro for free!", the middle in the accent.
    static let introLead = "Want to unlock your "
    static let introAccent = "brain's full potential"
    static let introTail = "?\nTry Pro for free!"
    /// "We'll remind you 1 day before your free trial ends", the middle in the accent.
    static let reminderLead = "We'll "
    static let reminderAccent = "remind you 1 day"
    static let reminderTail = " before your free trial ends"
    static let reminderSubtitle = "No surprises. Cancel any time in your App\u{00A0}Store settings."
    static let offerLead = "Unlock "
    static let offerAccent = "every game"
    /// A non-breaking hyphen keeps "self-check" on one line.
    static let offerTail = " and self\u{2011}check"
    static let benefits: [Benefit] = [
        Benefit(symbol: "gamecontroller.fill", text: "All six games, every level"),
        Benefit(symbol: "list.clipboard.fill", text: "Every self-check and report"),
        Benefit(symbol: "figure.run", text: "Longer daily workouts"),
        Benefit(symbol: "chart.xyaxis.line", text: "Your full brain-skill progress"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .weekly, packageID: "$rc_weekly", title: "Weekly", days: 7, badge: "FREE TRIAL",
                   mockPrice: 7.99, mockTrialDays: 3),
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", days: 365, badge: "BEST VALUE",
                   mockPrice: 39.99),
    ]
    static let defaultPlan: PlanID = .weekly
    static let security = "Secured with the App\u{00A0}Store. Cancel any time."
    static let footnote = "Renews automatically until you cancel in your App\u{00A0}Store settings."
}
