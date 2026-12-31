import Foundation

/// Copy and length of the local free trial that starts on the first save (a soft paywall).
enum TrialConfig {
    static let days = 7
    static let startedTitle = "Your free trial has started"
    static let startedMessage = "Everything in \(AppConfig.name) is unlocked for the next \(days) days. We'll let you know before your free trial ends."
    static let endsSoonTitle = "Your free trial ends tomorrow"
    static let endsSoonMessage = "Everything you logged stays here to read. Subscribe to keep adding."
    static let keepTitle = "Subscribe to keep"
    static let activeMessage = "You have full access to everything \(AppConfig.name) offers: tracking, reminders, trends, guides and every child's profile."
    static let endsTitle = "When your trial ends"
    /// Markdown: the bold part is rendered by `Text(LocalizedStringKey:)`.
    static let endsMessage = "\(AppConfig.name) will become **read-only**. Everything you logged stays here to read, but adding new entries needs a subscription."
    static let endedTitle = "Your free trial has ended"
    static let endedMessage = "Everything you logged is still here to read. Subscribe to keep tracking."
}
