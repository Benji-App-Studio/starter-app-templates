import Foundation

/// How active the person is on a usual day.
enum Activity: String, CaseIterable, Identifiable, Sendable {
    case low, medium, high
    var id: String { rawValue }
    var title: String {
        switch self {
        case .low: "Low activity"
        case .medium: "Medium activity"
        case .high: "High activity"
        }
    }
    var symbol: String {
        switch self {
        case .low: "figure.seated.side"
        case .medium: "figure.walk"
        case .high: "figure.run"
        }
    }
}
