import Foundation

/// Light and dust laid over the photo. Drawn by Core Image, so there are no texture files.
nonisolated enum LightOverlay: String, Codable, Sendable, CaseIterable, Identifiable {
    case none, leak, flare, dust, scratches

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "None"
        case .leak: "Leak"
        case .flare: "Flare"
        case .dust: "Dust"
        case .scratches: "Scratches"
        }
    }

    var symbol: String {
        switch self {
        case .none: "circle.slash"
        case .leak: "sun.haze"
        case .flare: "sun.max"
        case .dust: "aqi.low"
        case .scratches: "line.3.horizontal"
        }
    }

    var isPro: Bool { self != .none }
}
