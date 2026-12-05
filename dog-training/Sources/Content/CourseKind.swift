import Foundation

nonisolated enum CourseKind: String, Codable, Hashable, Sendable, CaseIterable {
    case basics, troubleshooting, program, game

    var title: String {
        switch self {
        case .basics: "Basics"
        case .troubleshooting: "Troubleshooting"
        case .program: "Programs"
        case .game: "Games"
        }
    }
}
