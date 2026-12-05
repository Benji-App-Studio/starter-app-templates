import Foundation

/// Everything the feed remembers between launches. Saved as one JSON value by `FeedSettings`.
struct FeedState: Codable, Equatable {
    /// "general", "favorites", "own", "mix" or a `LibraryCategory` id.
    var selection = FeedSelection.general
    /// Topic ids of the person's own mix.
    var mix: [String] = []
    /// "theme:<id>", "mix:<id>" or "custom:<uuid>".
    var themeChoice = ThemeChoice.theme(ThemeCatalog.defaultID).rawValue
    var recentThemes: [String] = []
    /// The alternate icon set name, nil for the primary icon.
    var iconName: String?
    var mutedWords: [String] = []
    /// An `AVSpeechSynthesisVoice` identifier, nil for the system default.
    var voiceID: String?
    var tracksStreak = true
    /// Days the person committed to on the streak sheet. 0 until they commit.
    var streakGoal = 0
    var watermark = false
    var reminders = ReminderPlan()
    /// One-time moments of the first session.
    var welcomeSeen = false
    var coachSeen = false
    var feedSetUp = false
    var streakIntroSeen = false
    var shareNudgeSeen = false
    var reviewAsked = false
    /// "Remind me later" on the widget page: Profile shows a card until it is closed.
    var widgetReminder = false
    /// When the free trial started, for the trial-end reminder.
    var trialStart: Date?
    var trialReminder = false
    var trialSheetSeen = false
    /// The day the feed order was last shuffled for, as days since the reference date.
    var shuffleDay = 0
}

enum FeedSelection {
    static let general = "general"
    static let favorites = "favorites"
    static let own = "own"
    static let mix = "mix"
    static let special = [general, favorites, own, mix]
}

/// How many reminders a day and between which times, in minutes from midnight.
struct ReminderPlan: Codable, Equatable {
    var isOn = false
    var count = 10
    var start = 9 * 60
    var end = 22 * 60

    static let countRange = 1...20

    /// Minutes the window lasts. An end at or before the start runs past midnight.
    var windowMinutes: Int {
        let span = end - start
        return span > 0 ? span : span + 24 * 60
    }
}
