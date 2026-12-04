import Foundation

nonisolated enum Identity: String, Codable, CaseIterable, Identifiable, Sendable {
    case woman, man, nonBinary, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .woman: "Woman"
        case .man: "Man"
        case .nonBinary: "Non-binary"
        case .other: "Other"
        }
    }
}
