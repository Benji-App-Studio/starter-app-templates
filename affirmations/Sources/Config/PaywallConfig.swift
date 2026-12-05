import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case weekly
    case yearly
}

struct PlanConfig: Sendable {
    let id: PlanID
    /// RevenueCat package identifier inside the default offering.
    let packageID: String
    let title: String
    /// Shown per period, e.g. "week" or "year".
    let period: String
    /// Price used by the mock purchase when no RevenueCat key is set.
    let mockPrice: Decimal
    /// Free-trial length the mock shows. Real trials come from the store product.
    var trialDays: Int?
}

struct TimelineStep: Identifiable, Hashable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
    /// The first step is already behind the person, so it is struck through.
    var isDone = false
}

enum PaywallStyle {
    /// The paywall designed in the RevenueCat dashboard (needs a key).
    case revenueCat
    /// The paywall in `Features/Paywall` (works with or without a key).
    case custom
}

/// One yearly plan with a free trial, explained as a timeline. The paywall is soft: it can be
/// closed, and it comes back as a sheet when a Premium topic, theme or tool is tapped.
enum PaywallConfig {
    /// Without a key the custom paywall is always used.
    static let style: PaywallStyle = .custom
    static let trialHeadline = "How your free trial works"
    static let trialSubheadline = "You pay nothing today"
    /// Shown instead when the store product has no free trial.
    static let plainHeadline = "Open all of \(AppConfig.name)"
    static let plainSubheadline = "Every topic, theme and tool, kept on your phone"
    static let reminderLabel = "Remind me before the trial ends"
    static let benefits: [Benefit] = [
        Benefit(symbol: "square.grid.2x2", text: "All \(LibraryCategory.all.count) topics and your own mixes"),
        Benefit(symbol: "paintbrush", text: "Every theme, theme mixes and your own themes"),
        Benefit(symbol: "square.stack", text: "Unlimited collections and own affirmations"),
    ]
    static let plans: [PlanConfig] = [
        PlanConfig(id: .yearly, packageID: "$rc_annual", title: "Yearly", period: "year", mockPrice: 29.99, trialDays: 3),
    ]
    static let defaultPlan: PlanID = .yearly
    static let footnote = "Cancel anytime in Settings. Payment is charged to your Apple ID."

    /// What a free account can keep before Premium is needed.
    static let freeOwnAffirmations = 5
    static let freeCollections = 1

    static func timeline(trialDays: Int) -> [TimelineStep] {
        [
            TimelineStep(symbol: "checkmark.circle", title: "Set up \(AppConfig.name)", detail: "Done. It already fits your answers", isDone: true),
            TimelineStep(symbol: "lock.open", title: "Today: everything opens", detail: "All topics, themes and tools"),
            TimelineStep(symbol: "bell", title: "Day \(max(trialDays - 1, 1)): a reminder, if you want one", detail: "Switch it on below and we tell you a day before"),
            TimelineStep(symbol: "diamond", title: "Day \(trialDays): the trial ends", detail: "Your plan starts. Cancel any time before"),
        ]
    }
}
