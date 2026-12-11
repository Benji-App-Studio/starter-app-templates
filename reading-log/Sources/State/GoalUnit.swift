import Foundation

/// What the daily goal counts.
nonisolated enum GoalUnit: String, CaseIterable, Identifiable, Codable, Sendable {
    case minutes, pages

    var id: String { rawValue }

    var title: String {
        switch self {
        case .minutes: "Minutes"
        case .pages: "Pages"
        }
    }

    var noun: String { rawValue }
}
