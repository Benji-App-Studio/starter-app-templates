import Foundation

/// One daily reminder: what it is for, whether it is on, and its time as minutes after midnight.
struct ReminderSlot: Codable, Hashable, Identifiable, Sendable {
    enum Kind: String, Codable, CaseIterable, Sendable {
        case journalMorning, journalEvening, journalMidday, affirmation, vision, zen

        var section: String {
            switch self {
            case .journalMorning, .journalEvening, .journalMidday: "For Journal"
            case .affirmation: "For Affirmations"
            case .vision: "For Vision Board"
            case .zen: "For Daily Zen"
            }
        }

        var symbol: String {
            switch self {
            case .journalMorning: "sunrise"
            case .journalEvening: "moon.stars"
            case .journalMidday: "sun.max"
            case .affirmation: "heart"
            case .vision: "photo.on.rectangle"
            case .zen: "leaf"
            }
        }

        /// The notification text.
        var message: (title: String, body: String) {
            switch self {
            case .journalMorning: ("Good morning", "What are you looking forward to today? Write one line.")
            case .journalEvening: ("Before you sleep", "Name three good things from today.")
            case .journalMidday: ("A small pause", "Notice one thing going well right now.")
            case .affirmation: ("Your affirmations", "Take a minute to play your affirmations.")
            case .vision: ("Your vision board", "Look at your board and picture the goal.")
            case .zen: ("Daily Zen", "Today's quote and thought are waiting.")
            }
        }

        var defaultMinutes: Int {
            switch self {
            case .journalMorning: 8 * 60
            case .journalEvening: 21 * 60
            case .journalMidday: 13 * 60
            case .affirmation: 8 * 60 + 15
            case .vision: 20 * 60
            case .zen: 9 * 60
            }
        }
    }

    var kind: Kind
    var isOn: Bool
    var minutes: Int

    var id: Kind { kind }

    init(kind: Kind, isOn: Bool = false, minutes: Int? = nil) {
        self.kind = kind
        self.isOn = isOn
        self.minutes = minutes ?? kind.defaultMinutes
    }

    /// Morning and evening journal reminders start on, as in onboarding.
    static let defaults: [ReminderSlot] = Kind.allCases.map {
        ReminderSlot(kind: $0, isOn: $0 == .journalMorning || $0 == .journalEvening)
    }

    /// The time as a date today, for a `DatePicker`.
    var time: Date {
        get { Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
    }

    var timeText: String {
        time.formatted(date: .omitted, time: .shortened)
    }
}
