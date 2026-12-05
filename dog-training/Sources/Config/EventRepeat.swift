import Foundation

/// How a calendar event repeats.
nonisolated enum EventRepeat: String, CaseIterable, Identifiable, Sendable {
    case none, daily, weekly, monthly, yearly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "Never"
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .yearly: "Annually"
        }
    }
}
