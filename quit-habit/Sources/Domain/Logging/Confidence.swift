import Foundation

/// "My confidence" on the check-in, shown as weather from storm to sun.
nonisolated enum Confidence: Int, Codable, CaseIterable, Identifiable, Sendable {
    case not = 1, slightly, somewhat, fairly, highly

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .not: "Not confident"
        case .slightly: "Slightly confident"
        case .somewhat: "Somewhat confident"
        case .fairly: "Fairly confident"
        case .highly: "Highly confident"
        }
    }

    var art: Art {
        switch self {
        case .not: .weatherStorm
        case .slightly: .weatherRain
        case .somewhat: .weatherCloudy
        case .fairly: .weatherPartsun
        case .highly: .weatherSunny
        }
    }
}
