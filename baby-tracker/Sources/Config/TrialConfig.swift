import Foundation

/// Copy and length of the local free trial that starts on the first save (a soft paywall).
enum TrialConfig {
    static let days = 7
    static let startedTitle = "Your free trial has started"
    static let startedMessage = "Everything in \(AppConfig.name) is unlocked for the next 7 days. We'll let you know before your free trial ends."
    static let readOnlyLine = "When your trial ends, \(AppConfig.name) will become read-only."
    static let keepTitle = "Subscribe to keep"
    static let keep = [
        "Track feeding, sleep, diapers, postpartum & more",
        "Unlimited child profiles",
        "Reminders for feeds, naps and pumping",
        "Milestones and growth",
        "Trends & history",
    ]
    static let optionsNote = "Opens the subscription options, where you can view plans and upgrade."
    static let activeMessage = "You have full access to everything \(AppConfig.name) offers: tracking, reminders, trends, guides and every child's profile."
    static let endsTitle = "When your trial ends"
    /// Markdown: the bold part is rendered by `Text(LocalizedStringKey:)`.
    static let endsMessage = "\(AppConfig.name) will become **read-only**. Everything you logged stays here to read, but adding new entries needs a subscription."
    static let endedTitle = "Your free trial has ended"
    static let endedMessage = "Everything you logged is still here to read. Subscribe to keep tracking."
}
