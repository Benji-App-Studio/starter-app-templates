import Foundation

/// Categories for Circle posts.
nonisolated enum CircleCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case journey, cravings, tips, wins, questions

    var id: String { rawValue }

    var title: String {
        switch self {
        case .journey: "My journey"
        case .cravings: "Cravings"
        case .tips: "Tips"
        case .wins: "Victories"
        case .questions: "Questions"
        }
    }
}
