import Foundation

/// Build habits count up to a goal; quit habits succeed by staying at or under an allowance.
nonisolated enum HabitKind: String, CaseIterable, Identifiable, Sendable {
    case build, quit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .build: "Build"
        case .quit: "Quit"
        }
    }

    /// The goal field's label in the editor.
    var goalLabel: String {
        switch self {
        case .build: "Goal a day"
        case .quit: "At most a day"
        }
    }

    func isMet(value: Int, goal: Int) -> Bool {
        switch self {
        case .build: value >= goal
        case .quit: value <= goal
        }
    }
}
