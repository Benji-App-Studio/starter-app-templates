import Foundation

/// What a family chose to track in onboarding and Edit Activities. Baby activities and the parent's
/// own postpartum ones share one list so the same switch drives onboarding, cards, History and Trends.
enum TrackedActivity: String, CaseIterable, Identifiable, Codable, Sendable {
    case breastfeeding, bottle, solids, combo, pumping, diapers, sleep, routines, firsts, growth, milestones, medical, vaccines
    case hydration, nutrition, parentHealth, mood, journal, parentRoutines, parentSleep

    var id: String { rawValue }

    static let baby: [TrackedActivity] = [.breastfeeding, .bottle, .solids, .combo, .pumping, .diapers, .sleep, .routines, .firsts, .growth, .milestones, .medical, .vaccines]
    static let parent: [TrackedActivity] = [.hydration, .nutrition, .parentHealth, .mood, .journal, .parentRoutines, .parentSleep]

    var isParent: Bool { Self.parent.contains(self) }

    var title: String {
        switch self {
        case .breastfeeding: "Breastfeeding"
        case .bottle: "Bottle Feeding"
        case .solids: "Solid Feeding"
        case .combo: "Combo Feeding"
        case .pumping: "Pumping"
        case .diapers: "Diaper Changes"
        case .sleep, .parentSleep: "Sleep"
        case .routines, .parentRoutines: "Routines"
        case .firsts: "Baby Firsts"
        case .growth: "Growth"
        case .milestones: "Milestones"
        case .medical: "Medical"
        case .vaccines: "Vaccines"
        case .hydration: "Hydration"
        case .nutrition: "Nutrition"
        case .parentHealth: "Health"
        case .mood: "Mood"
        case .journal: "Journal"
        }
    }

    var kind: LogKind {
        switch self {
        case .breastfeeding: .breastfeed
        case .bottle: .bottle
        case .solids: .solids
        case .combo: .combo
        case .pumping: .pump
        case .diapers: .diaper
        case .sleep: .sleep
        case .routines: .routine
        case .firsts: .first
        case .growth: .growth
        case .milestones: .milestone
        case .medical: .medical
        case .vaccines: .vaccine
        case .hydration: .hydration
        case .nutrition: .nutrition
        case .parentHealth: .parentHealth
        case .mood: .mood
        case .journal: .journal
        case .parentRoutines: .parentRoutine
        case .parentSleep: .parentSleep
        }
    }

    var icon: String { kind.icon }
}
