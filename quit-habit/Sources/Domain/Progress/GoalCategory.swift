import SwiftUI

/// The nine goal categories on the dashboard grid, each a timeline of targets.
nonisolated enum GoalCategory: String, CaseIterable, Identifiable, Sendable {
    case progress, money, units, time, cravings, wellbeing, breathing, explore, trophies

    var id: String { rawValue }

    var title: String {
        switch self {
        case .progress: "Progress"
        case .money: "Money"
        case .units: "Cigarettes"
        case .time: "Time"
        case .cravings: "Cravings"
        case .wellbeing: "Wellbeing"
        case .breathing: "Breathing"
        case .explore: "Explore"
        case .trophies: "Trophies"
        }
    }

    var symbol: String {
        switch self {
        case .progress: "flag.checkered"
        case .money: "banknote"
        case .units: "nosign"
        case .time: "hourglass"
        case .cravings: "shield"
        case .wellbeing: "face.smiling"
        case .breathing: "wind"
        case .explore: "book"
        case .trophies: "trophy"
        }
    }

    @MainActor var tint: Color {
        switch self {
        case .progress: Theme.sun
        case .money: Theme.mint
        case .units: Theme.coral
        case .time: Theme.accent
        case .cravings: Color(light: 0x2E9BD6, dark: 0x6CC4F2)
        case .wellbeing: Color(light: 0x1E9E8F, dark: 0x4FD6C4)
        case .breathing: Color(light: 0x5B7BE0, dark: 0x8EA8FF)
        case .explore: Theme.lilac
        case .trophies: Color(light: 0xD08A1E, dark: 0xF2B84B)
        }
    }

    var metric: GoalMetric {
        switch self {
        case .progress: .days
        case .money: .money
        case .units: .units
        case .time: .hours
        case .cravings: .cravings
        case .wellbeing: .checkIns
        case .breathing: .breaths
        case .explore: .articles
        case .trophies: .trophies
        }
    }

    var targets: [Double] {
        switch self {
        case .progress: [1.0 / 24, 0.5, 1, 2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90, 120, 180, 270, 365, 545, 730]
        case .money: [5, 10, 20, 50, 100, 200, 500, 1_000, 2_000, 5_000]
        case .units: [10, 20, 50, 100, 200, 500, 1_000, 2_000, 5_000, 10_000]
        case .time: [1, 2, 5, 10, 24, 48, 100, 200, 500]
        case .cravings: [1, 3, 5, 10, 25, 50, 100]
        case .wellbeing: [1, 3, 7, 14, 30, 60, 100, 200]
        case .breathing: [1, 3, 5, 10, 25, 50]
        case .explore: [1, 3, 5, 8, 12]
        case .trophies: [1, 3, 5, 8, 12]
        }
    }

    var goals: [Goal] {
        targets.indices.map { Goal(category: self, index: $0) }
    }
}
