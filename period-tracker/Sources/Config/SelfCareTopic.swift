import Foundation

/// The segmented tabs at the top of Self Care.
enum SelfCareTopic: String, CaseIterable, Identifiable, Sendable {
    case discover, period, symptoms, sleep

    var id: String { rawValue }

    var title: String {
        switch self {
        case .discover: "Discover"
        case .period: "Period"
        case .symptoms: "Symptoms"
        case .sleep: "Better Sleep"
        }
    }
}
