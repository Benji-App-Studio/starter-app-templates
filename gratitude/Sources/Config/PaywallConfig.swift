import Foundation

/// A soft paywall: a yearly plan with a free trial explained as a timeline, plus a monthly plan under
/// "View all plans". It can be closed; locked decks, challenges and extra boards bring it back as a sheet.
enum PaywallConfig {
    /// Without a RevenueCat key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let trialHeadline = "How your free trial works"
    /// Shown instead when the store product has no free trial.
    static let plainHeadline = "Unlock all of \(AppConfig.name)"
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 7),
        PlanConfig(id: .monthly, packageID: "$rc_monthly", title: "Monthly", period: "month", mockPrice: 5.99),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."
    /// What Premium adds, for the plan list and the no-trial paywall.
    static let benefits: [String] = [
        "Every affirmation deck and challenge",
        "As many vision boards as you like",
        "Your journal, folders and boards, kept on your phone",
    ]

    /// How many vision boards a free account can keep.
    static let freeBoards = 1

    static func timeline(trialDays: Int, start: Date = .now) -> [TimelineStep] {
        let reminderDay = max(trialDays - 2, 1)
        let end = Calendar.current.date(byAdding: .day, value: trialDays, to: start) ?? start
        return [
            TimelineStep(symbol: "checkmark", title: "Set up \(AppConfig.name)", detail: "You created your profile", isDone: true),
            TimelineStep(symbol: "lock.open", title: "Today: Get Instant Access", detail: "Every deck, challenge and board opens"),
            TimelineStep(symbol: "bell", title: "Day \(reminderDay): Trial Reminder", detail: "We send you a notification. Cancel anytime in a few taps"),
            TimelineStep(symbol: "star", title: "Day \(trialDays): Trial Ends", detail: "Your subscription starts on \(end.formatted(.dateTime.month(.wide).day()))"),
        ]
    }
}
