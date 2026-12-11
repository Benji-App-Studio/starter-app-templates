import Foundation

/// What onboarding learned. Every field changes something the person can see: the name in the
/// lines, the topics in the General mix, the practice length, the reminder defaults.
struct Profile: Codable, Equatable {
    var heardFrom: String?
    var name = ""
    var age: String?
    var gender: String?
    var zodiac: String?
    var belief: String?
    var relationship: String?
    var familiarity: String?
    /// Minutes a day: 1, 3 or 10.
    var minutes: String?
    var mood: String?
    var reasons: [String] = []
    /// Topic ids from `LibraryCategory.topics`. Edited later in Content preferences.
    var topics: [String] = []
    var practices: [String] = []
    var accepting: [String] = []
    var goals = ""
    var achieve: [String] = []

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var hasName: Bool { !trimmedName.isEmpty }

    /// Lines read in one practice session, from the daily time goal.
    var practiceLength: Int {
        switch minutes {
        case "10": 30
        case "3": 12
        default: 5
        }
    }

    var minutesGoal: Int { Int(minutes ?? "") ?? 1 }

    /// The reminder count offered first: fewer for someone new to affirmations.
    var suggestedReminderCount: Int {
        switch familiarity {
        case "new": 6
        case "regular": 14
        default: 10
        }
    }

    /// Single answers by step id, for the onboarding option lists.
    subscript(single id: String) -> String? {
        get {
            switch id {
            case "heard": heardFrom
            case "age": age
            case "gender": gender
            case "zodiac": zodiac
            case "belief": belief
            case "relationship": relationship
            case "familiarity": familiarity
            case "minutes": minutes
            case "mood": mood
            default: nil
            }
        }
        set {
            switch id {
            case "heard": heardFrom = newValue
            case "age": age = newValue
            case "gender": gender = newValue
            case "zodiac": zodiac = newValue
            case "belief": belief = newValue
            case "relationship": relationship = newValue
            case "familiarity": familiarity = newValue
            case "minutes": minutes = newValue
            case "mood": mood = newValue
            default: break
            }
        }
    }

    /// Multi answers by step id.
    subscript(multi id: String) -> [String] {
        get {
            switch id {
            case "reasons": reasons
            case "topics": topics
            case "practices": practices
            case "accepting": accepting
            case "achieve": achieve
            default: []
            }
        }
        set {
            switch id {
            case "reasons": reasons = newValue
            case "topics": topics = newValue
            case "practices": practices = newValue
            case "accepting": accepting = newValue
            case "achieve": achieve = newValue
            default: break
            }
        }
    }
}
