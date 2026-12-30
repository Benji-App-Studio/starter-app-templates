import Foundation

/// The groups in the list of moves.
enum BodyArea: String, CaseIterable, Identifiable {
    case cardio, legs, core, arms

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cardio: "Cardio"
        case .legs: "Legs and glutes"
        case .core: "Core"
        case .arms: "Arms and chest"
        }
    }

    var exercises: [Exercise] { Exercise.allCases.filter { $0.area == self } }
}
