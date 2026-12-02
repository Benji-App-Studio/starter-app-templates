import Foundation

/// The `spend` onboarding answer: what the habit cost per day.
nonisolated enum SpendID: String, CaseIterable, Codable {
    case under5
    case fiveTo10 = "5to10"
    case tenTo20 = "10to20"
    case over20

    /// The middle of each band, used as the starting daily cost.
    var costPerDay: Double {
        switch self {
        case .under5: 3
        case .fiveTo10: 7.5
        case .tenTo20: 15
        case .over20: 25
        }
    }
}
