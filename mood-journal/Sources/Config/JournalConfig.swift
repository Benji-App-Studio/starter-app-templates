import Foundation

/// The journal's own copy: mood words, tags, daily prompts and the reminder. A non-coder edits this.
/// The prompt keys are the option ids of the onboarding `focus` question, and the reminder hours are
/// keyed by the `checkInTime` option ids; change both files together.
enum JournalConfig {
    /// Awful to great.
    static let moodWords = ["Awful", "Low", "Okay", "Good", "Great"]

    /// What a day was about. A fixed set keeps the trends comparable.
    static let tags: [TagOption] = [
        TagOption(label: "Work", symbol: "briefcase"),
        TagOption(label: "Family", symbol: "house"),
        TagOption(label: "Friends", symbol: "person.2"),
        TagOption(label: "Partner", symbol: "heart"),
        TagOption(label: "Health", symbol: "cross.case"),
        TagOption(label: "Sleep", symbol: "bed.double"),
        TagOption(label: "Exercise", symbol: "figure.walk"),
        TagOption(label: "Food", symbol: "fork.knife"),
        TagOption(label: "Money", symbol: "banknote"),
        TagOption(label: "Weather", symbol: "cloud.sun"),
        TagOption(label: "Rest", symbol: "cup.and.saucer"),
        TagOption(label: "Hobbies", symbol: "paintpalette"),
    ]

    static func symbol(forTag label: String) -> String? {
        tags.first { $0.label == label }?.symbol
    }

    private static let gratitudePlaceholder = "One thing today you are glad happened"

    /// Keyed by the `focus` answer.
    private static let prompts: [String: NotePrompt] = [
        "patterns": NotePrompt(
            defaultKind: .free,
            free: "What shaped the day?",
            gratitude: gratitudePlaceholder,
            planLine: "Each day asks what shaped your mood, and Trends connects the dots"
        ),
        "gratitude": NotePrompt(
            defaultKind: .gratitude,
            free: "Anything else from today",
            gratitude: "What are you grateful for today?",
            planLine: "Each day starts with a gratitude line"
        ),
        "stress": NotePrompt(
            defaultKind: .free,
            free: "What is on your mind? Leave it here.",
            gratitude: gratitudePlaceholder,
            planLine: "Each day gives you room to put worries down"
        ),
        "habit": NotePrompt(
            defaultKind: .free,
            free: "A few words about today",
            gratitude: gratitudePlaceholder,
            planLine: "A short daily note, and a streak that grows"
        ),
    ]

    /// The prompt for the onboarding focus; a missing or unknown answer gets the plain record.
    static func prompt(forFocus focus: String?) -> NotePrompt {
        focus.flatMap { prompts[$0] } ?? prompts["habit"] ?? NotePrompt(
            defaultKind: .free, free: "", gratitude: gratitudePlaceholder, planLine: ""
        )
    }

    /// Reminder hour for each `checkInTime` answer.
    private static let reminderHours: [String: Int] = ["morning": 8, "midday": 13, "evening": 20, "night": 22]

    /// The hour the onboarding answer stands for; evening when nothing was answered.
    static func defaultReminderHour(forAnswer answer: String?) -> Int {
        answer.flatMap { reminderHours[$0] } ?? 20
    }

    /// Longest note a day keeps, in characters.
    static let noteLimit = 2000

    /// Hours offered on the reminder time screen, 6 AM to 11 PM.
    static let reminderHourChoices = Array(6...23)
    static let reminderTitle = "How was today?"
    static let reminderBody = "Slide to your mood and write a line in \(AppConfig.name)."
}
