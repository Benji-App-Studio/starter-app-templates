import Foundation

/// With familiarity, sets the starting level.
enum Flexibility: String, AnswerChoice, Codable, Sendable {
    case notAtAll, somewhat, pretty

    var title: String {
        switch self {
        case .notAtAll: "Not at all"
        case .somewhat: "Somewhat flexible"
        case .pretty: "Pretty flexible"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .notAtAll: "noa-bridge"
        case .somewhat: "noa-forward-fold"
        case .pretty: "noa-straddle"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .notAtAll: "That is fine. You start with short holds."
        case .somewhat: "A good place to start from."
        case .pretty: "Then I give you longer holds."
        }
    }
}
