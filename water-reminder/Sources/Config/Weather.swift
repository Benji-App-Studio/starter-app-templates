import Foundation

/// The usual weather where the person lives.
enum Weather: String, CaseIterable, Identifiable, Sendable {
    case hot, warm, temperate, cold
    var id: String { rawValue }
    var title: String {
        switch self {
        case .hot: "Hot"
        case .warm: "Warm"
        case .temperate: "Temperate"
        case .cold: "Cold"
        }
    }
    var symbol: String {
        switch self {
        case .hot: "sun.max"
        case .warm: "sun.min"
        case .temperate: "cloud.sun"
        case .cold: "snowflake"
        }
    }
}
