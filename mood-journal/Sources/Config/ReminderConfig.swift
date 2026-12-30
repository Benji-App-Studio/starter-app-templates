import Foundation

/// The words and times of the two local notifications the app schedules.
enum ReminderConfig {
    /// The daily reminder's hour when the person has not picked one.
    static let defaultHour = 20
    static let dailyTitle = "Time for a little check-in"
    static let dailyBody = "How are you feeling? It takes less than a minute."
    /// The trial reminder fires at this hour on its day.
    static let trialHour = 10
    static var trialTitle: String { "Your free trial ends in \(OnboardingConfig.reminderDaysBefore) days" }
    static let trialBody = "Keep going, or cancel in Settings › Apple ID › Subscriptions before it renews."
    static let trialPromptTitle = "Want Us to Remind You When Your Trial Ends?"
    static let trialPromptBody = "Let us track your trial period for you – enable notifications."
    static let trialEnabledTitle = "Great! Notifications Enabled"
    static var trialEnabledBody: String { "We'll remind you \(OnboardingConfig.reminderDaysBefore) days before your trial ends." }
}
