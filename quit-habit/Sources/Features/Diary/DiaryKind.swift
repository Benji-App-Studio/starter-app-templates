import SwiftUI

/// The groups a diary entry belongs to. Each one has a colour on the timeline and a filter chip.
enum DiaryKind: String, CaseIterable, Identifiable {
    case checkIn, craving, memory, milestone, slip, breathing, circle

    var id: String { rawValue }

    /// The filter chip.
    var title: String {
        switch self {
        case .checkIn: "Check-ins"
        case .craving: "Cravings"
        case .memory: "Memories"
        case .milestone: "Milestones"
        case .slip: "Slips"
        case .breathing: "Breathing"
        case .circle: "Circle"
        }
    }

    var symbol: String {
        switch self {
        case .checkIn: "sun.max.fill"
        case .craving: "shield.lefthalf.filled"
        case .memory: "square.and.pencil"
        case .milestone: "trophy.fill"
        case .slip: "smoke.fill"
        case .breathing: "wind"
        case .circle: "person.2.fill"
        }
    }

    /// The rail node and the icon circle.
    var tint: Color {
        switch self {
        case .checkIn: Theme.sun
        case .craving: Theme.mint
        case .memory: Theme.coral
        case .milestone: Theme.accent
        case .slip: Theme.lilac
        case .breathing: BreathingExercise.heal.tint
        case .circle: Theme.accent
        }
    }

    /// The same colour as small text on a card, deep enough to read.
    var ink: Color {
        switch self {
        case .checkIn: Theme.sunInk
        case .craving: Theme.mintInk
        case .memory: Theme.coralInk
        case .milestone, .circle: Theme.accentInk
        case .slip: Theme.lilac
        case .breathing: Theme.mintInk
        }
    }

    /// Entries the person writes about a day. With none of these the Diary shows how to start.
    var isPersonal: Bool {
        switch self {
        case .checkIn, .craving, .memory, .slip: true
        case .milestone, .breathing, .circle: false
        }
    }
}
