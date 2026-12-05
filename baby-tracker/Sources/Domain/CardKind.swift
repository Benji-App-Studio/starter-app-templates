import SwiftUI

/// A block on the Activity dashboard. Some blocks hold several kinds (Feed holds four).
enum CardKind: String, CaseIterable, Identifiable {
    case feed, pump, diaper, sleep, routines, firsts, growth, health
    case hydration, nutrition, parentHealth, mood, journal, parentRoutines, parentSleep

    var id: String { rawValue }

    static let baby: [CardKind] = [.feed, .pump, .diaper, .sleep, .routines, .firsts, .growth, .health]
    static let parent: [CardKind] = [.hydration, .nutrition, .parentHealth, .mood, .journal, .parentRoutines, .parentSleep]

    var title: String {
        switch self {
        case .feed: "Feed"
        case .pump: "Pump"
        case .diaper: "Diaper"
        case .sleep, .parentSleep: "Sleep"
        case .routines, .parentRoutines: "Routines"
        case .firsts: "Baby Firsts"
        case .growth: "Growth"
        case .health, .parentHealth: "Health"
        case .hydration: "Hydration"
        case .nutrition: "Nutrition"
        case .mood: "Mood"
        case .journal: "Journal"
        }
    }

    /// The activities that make this card appear; it shows when any one is switched on.
    var activities: [TrackedActivity] {
        switch self {
        case .feed: [.breastfeeding, .bottle, .solids, .combo]
        case .pump: [.pumping]
        case .diaper: [.diapers]
        case .sleep: [.sleep]
        case .routines: [.routines]
        case .firsts: [.firsts]
        case .growth: [.growth, .milestones]
        case .health: [.medical, .vaccines]
        case .hydration: [.hydration]
        case .nutrition: [.nutrition]
        case .parentHealth: [.parentHealth]
        case .mood: [.mood]
        case .journal: [.journal]
        case .parentRoutines: [.parentRoutines]
        case .parentSleep: [.parentSleep]
        }
    }

    var kinds: [LogKind] { activities.map(\.kind) }
    var icon: String { kinds[0].icon }
    var tint: Color { kinds[0].tint }

    /// What the empty card invites, e.g. "Track a feeding session".
    var emptyText: String {
        switch self {
        case .feed: "Track a feeding session"
        case .pump: "Track a pumping session"
        case .diaper: "Track a diaper change"
        case .sleep: "Track a nap or night sleep"
        case .routines: "Track bath, tummy time and more"
        case .firsts: "Save a first smile, word or step"
        case .growth: "Add weight, height and head size"
        case .health: "Track medicine, temperature and vaccines"
        case .hydration: "Track a glass of water"
        case .nutrition: "Track a meal or snack"
        case .parentHealth: "Track how your body feels"
        case .mood: "Check in with yourself"
        case .journal: "Write a few lines about today"
        case .parentRoutines: "Track a walk, stretch or shower"
        case .parentSleep: "Track your rest"
        }
    }

    /// The word used in "Last ___".
    var lastNoun: String {
        switch self {
        case .feed: "feeding"
        case .pump: "pump"
        case .diaper: "change"
        case .sleep, .parentSleep: "sleep"
        case .routines, .parentRoutines: "routine"
        case .firsts: "first"
        case .growth: "measurement"
        case .health, .parentHealth: "entry"
        case .hydration: "drink"
        case .nutrition: "meal"
        case .mood: "check-in"
        case .journal: "entry"
        }
    }
}
