import SwiftUI

/// A block on the Activity dashboard. Some blocks hold several kinds (Feed holds four).
enum CardKind: String, CaseIterable, Identifiable {
    case feed, pump, diaper, sleep, routines, firsts, growth, health
    case hydration, nutrition, parentHealth, mood, journal, parentRoutines, parentSleep

    var id: String { rawValue }

    static let baby: [CardKind] = [.feed, .diaper, .sleep, .pump, .routines, .firsts, .growth, .health]
    static let parent: [CardKind] = [.hydration, .nutrition, .parentHealth, .mood, .journal, .parentRoutines, .parentSleep]

    /// Logged many times a day, so they get a tile on Activity.
    static let quick: Set<CardKind> = [.feed, .diaper, .sleep, .pump, .hydration, .nutrition, .mood, .parentSleep]

    var title: String {
        switch self {
        case .feed: "Feed"
        case .pump: "Pump"
        case .diaper: "Diaper"
        case .sleep, .parentSleep: "Sleep"
        case .routines, .parentRoutines: "Routines"
        case .firsts: "Baby firsts"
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

    /// What the tile invites while nothing was logged lately.
    var emptyText: String {
        switch self {
        case .feed: "Log a feed"
        case .pump: "Log a pumping"
        case .diaper: "Log a change"
        case .sleep, .parentSleep: "Log a sleep"
        case .hydration: "Log a drink"
        case .nutrition: "Log a meal"
        default: "Check in"
        }
    }
}
