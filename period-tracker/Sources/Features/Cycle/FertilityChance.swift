import Foundation

/// The "chance of getting pregnant" line on Today and in the calendar.
enum FertilityChance: Sendable {
    case low, medium, high

    var title: String {
        switch self {
        case .low: "Low chance of getting pregnant"
        case .medium: "Medium chance of getting pregnant"
        case .high: "High chance of getting pregnant"
        }
    }

    var shortTitle: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }
}
