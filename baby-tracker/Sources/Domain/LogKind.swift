import SwiftUI

/// One kind of thing that can be logged. Every `LogEntry` has exactly one.
enum LogKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case breastfeed, bottle, solids, combo, pump, diaper, sleep, routine, first, growth, milestone, medical, vaccine
    case hydration, nutrition, parentHealth, mood, journal, parentRoutine, parentSleep

    var id: String { rawValue }

    var title: String {
        switch self {
        case .breastfeed: "Breastfeed"
        case .bottle: "Bottle Feed"
        case .solids: "Solids"
        case .combo: "Combo Feed"
        case .pump: "Pump"
        case .diaper: "Diaper"
        case .sleep, .parentSleep: "Sleep"
        case .routine, .parentRoutine: "Routine"
        case .first: "Baby First"
        case .growth: "Growth"
        case .milestone: "Milestone"
        case .medical: "Medical"
        case .vaccine: "Vaccine"
        case .hydration: "Hydration"
        case .nutrition: "Nutrition"
        case .parentHealth: "Health"
        case .mood: "Mood"
        case .journal: "Journal"
        }
    }

    var icon: String {
        switch self {
        case .breastfeed: "icon-breastfeed"
        case .bottle: "icon-bottle"
        case .solids: "icon-solids"
        case .combo: "icon-combo"
        case .pump: "icon-pump"
        case .diaper: "icon-diaper"
        case .sleep: "icon-sleep"
        case .routine: "icon-bath"
        case .first: "icon-firsts"
        case .growth: "icon-growth"
        case .milestone: "icon-milestones"
        case .medical: "icon-medical"
        case .vaccine: "icon-vaccine"
        case .hydration: "icon-hydration"
        case .nutrition: "icon-nutrition"
        case .parentHealth: "icon-health"
        case .mood: "mood-happy"
        case .journal: "icon-journal"
        case .parentRoutine: "icon-tea"
        case .parentSleep: "icon-rest"
        }
    }

    var tint: Color {
        switch self {
        case .breastfeed, .bottle, .solids, .combo: Theme.Tint.feed
        case .pump: Theme.Tint.pump
        case .diaper: Theme.Tint.diaper
        case .sleep, .parentSleep: Theme.Tint.sleep
        case .routine, .parentRoutine: Theme.Tint.routine
        case .first: Theme.Tint.firsts
        case .growth, .milestone: Theme.Tint.growth
        case .medical, .vaccine, .parentHealth: Theme.Tint.health
        case .hydration: Theme.Tint.hydration
        case .nutrition: Theme.Tint.nutrition
        case .mood: Theme.Tint.mood
        case .journal: Theme.Tint.journal
        }
    }

    /// A strong color for bars in History and Trends, readable on the oat background.
    var barColor: Color {
        switch self {
        case .breastfeed, .bottle, .solids, .combo, .nutrition: Color(light: 0xE0B43A, dark: 0xE8C55E)
        case .pump: Color(light: 0xE0806A, dark: 0xF0A08C)
        case .diaper, .journal: Color(light: 0xB08F64, dark: 0xCFB089)
        case .sleep, .parentSleep, .hydration: Color(light: 0x5B93C7, dark: 0x86B6E2)
        case .routine, .parentRoutine: Color(light: 0x8B78D0, dark: 0xB2A2EC)
        case .first: Color(light: 0x3E9C88, dark: 0x6CC6B1)
        case .growth, .milestone, .mood: Color(light: 0x6E9F4A, dark: 0x9BCB78)
        case .medical, .vaccine, .parentHealth: Color(light: 0x9C6BBE, dark: 0xC69BE2)
        }
    }

    var isParent: Bool {
        switch self {
        case .hydration, .nutrition, .parentHealth, .mood, .journal, .parentRoutine, .parentSleep: true
        default: false
        }
    }

    /// Kinds whose entry can carry a running timer.
    var hasTimer: Bool {
        switch self {
        case .breastfeed, .pump, .sleep, .parentSleep, .combo: true
        default: false
        }
    }

    var isFeed: Bool { [.breastfeed, .bottle, .solids, .combo].contains(self) }
    nonisolated var isSleep: Bool { self == .sleep || self == .parentSleep }
}
