import Foundation

/// Which face of the reminder sheet to show.
enum ReminderPromptMode: String, Identifiable {
    /// Explains what reminders send and when, before the system prompt.
    case ask
    /// Says notifications are off and offers iOS Settings.
    case denied

    var id: String { rawValue }
}
