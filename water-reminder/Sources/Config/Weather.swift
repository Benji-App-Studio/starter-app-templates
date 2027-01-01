import Foundation

/// The usual weather where the person lives.
enum Weather: String, CaseIterable, Identifiable, Sendable {
    case hot, warm, temperate, cold
    var id: String { rawValue }
    var title: String {
        switch self {
        case .hot: "Hot"
        case .warm: "Warm"
        case .temperate: "Mild"
        case .cold: "Cold"
        }
    }
    var note: String {
        switch self {
        case .hot: "You sweat when you sit still"
        case .warm: "T-shirt weather"
        case .temperate: "A light jacket"
        case .cold: "Coat and gloves"
        }
    }
    var symbol: String {
        switch self {
        case .hot: "sun.max.fill"
        case .warm: "sun.min.fill"
        case .temperate: "cloud.sun.fill"
        case .cold: "snowflake"
        }
    }
}
