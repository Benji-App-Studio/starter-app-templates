import Foundation

nonisolated enum StartedAge: String, Codable, CaseIterable, Identifiable, Sendable {
    case under18, from18, from25, from35, from50, over65

    var id: String { rawValue }

    var lowestAge: Int {
        switch self {
        case .under18: 0
        case .from18: 18
        case .from25: 25
        case .from35: 35
        case .from50: 50
        case .over65: 65
        }
    }

    var title: String {
        switch self {
        case .under18: "Under 18"
        case .from18: "Between 18 and 24 years"
        case .from25: "Between 25 and 34 years"
        case .from35: "Between 35 and 49 years"
        case .from50: "Between 50 and 64 years"
        case .over65: "65 years or older"
        }
    }
}
