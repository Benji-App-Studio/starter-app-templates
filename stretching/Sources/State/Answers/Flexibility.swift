import Foundation

/// Onboarding step 6. With familiarity, sets the starting level.
enum Flexibility: String, ChatChoice, Codable, Sendable {
    case notAtAll, somewhat, pretty

    var title: String {
        switch self {
        case .notAtAll: "Not at all"
        case .somewhat: "Somewhat flexible"
        case .pretty: "Pretty flexible"
        }
    }
}
