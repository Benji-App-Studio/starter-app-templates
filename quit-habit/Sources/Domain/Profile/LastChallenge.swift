import Foundation

nonisolated enum LastChallenge: String, Codable, CaseIterable, Identifiable, Sendable {
    case confidence, negativeEvents, positiveEvents, support, socialPressure

    var id: String { rawValue }

    var title: String {
        switch self {
        case .confidence: "Lack of self-confidence"
        case .negativeEvents: "Negative life events"
        case .positiveEvents: "Positive life events"
        case .support: "A lack of support from my loved ones"
        case .socialPressure: "Social pressure to start smoking again"
        }
    }
}
