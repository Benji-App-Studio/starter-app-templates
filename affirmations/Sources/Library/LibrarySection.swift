import Foundation

enum LibrarySection: String, CaseIterable, Identifiable, Sendable {
    case popular, body, relationships, growth, hardDays, spirit, moments

    var id: String { rawValue }

    var title: String {
        switch self {
        case .popular: "Most popular"
        case .body: "Body & health"
        case .relationships: "Relationships"
        case .growth: "Growth"
        case .hardDays: "Hard days"
        case .spirit: "Spirit"
        case .moments: "Moments"
        }
    }
}
