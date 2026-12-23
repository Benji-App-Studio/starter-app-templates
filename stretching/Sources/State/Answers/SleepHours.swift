import Foundation

/// Onboarding step 11. Short sleepers see the Better Sleep program on Home.
enum SleepHours: String, ChatChoice, Codable, Sendable {
    case underFive, fiveSix, sevenEight, overEight

    var title: String {
        switch self {
        case .underFive: "Less than 5 hours"
        case .fiveSix: "5-6 hours"
        case .sevenEight: "7-8 hours"
        case .overEight: "More than 8 hours"
        }
    }
}

extension SleepHours {
    /// Under seven hours, Home suggests the Better Sleep program.
    var isShort: Bool { self == .underFive || self == .fiveSix }
}
