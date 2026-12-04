import Foundation

nonisolated enum FastingLevel: String, CaseIterable, Sendable {
    case beginner, regular, expert

    var title: String {
        switch self {
        case .beginner: "Beginner"
        case .regular: "Regular"
        case .expert: "Expert"
        }
    }
}
