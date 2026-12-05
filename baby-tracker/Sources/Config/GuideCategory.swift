import Foundation

enum GuideCategory: String, CaseIterable, Identifiable, Sendable {
    case feeding, sleep, recovery

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feeding: "Feeding"
        case .sleep: "Sleep"
        case .recovery: "You"
        }
    }
}
