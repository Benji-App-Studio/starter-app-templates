import Foundation

nonisolated enum CharacterRole: String, CaseIterable, Identifiable, Codable, Sendable {
    case main, secondary

    var id: String { rawValue }

    var title: String {
        switch self {
        case .main: "Main"
        case .secondary: "Secondary"
        }
    }
}
