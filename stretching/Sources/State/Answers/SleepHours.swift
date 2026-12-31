import Foundation

/// Short sleepers see the Better Sleep program on Home.
enum SleepHours: String, AnswerChoice, Codable, Sendable {
    case underFive, fiveSix, sevenEight, overEight

    var title: String {
        switch self {
        case .underFive: "Less than 5 hours"
        case .fiveSix: "5-6 hours"
        case .sevenEight: "7-8 hours"
        case .overEight: "More than 8 hours"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .underFive: "noa-supine-twist"
        case .fiveSix: "noa-knees-to-chest"
        case .sevenEight: "noa-butterfly"
        case .overEight: "noa-seated-twist"
        }
    }
}

extension SleepHours {
    /// Under seven hours, Home suggests the Better Sleep program.
    var isShort: Bool { self == .underFive || self == .fiveSix }
}
