import Foundation

/// The border a print gets.
nonisolated enum PhotoFrame: String, Codable, Sendable, CaseIterable, Identifiable {
    case none, instant, border, strip

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: "None"
        case .instant: "Instant"
        case .border: "Border"
        case .strip: "Strip"
        }
    }

    var symbol: String {
        switch self {
        case .none: "circle.slash"
        case .instant: "photo.artframe"
        case .border: "square"
        case .strip: "film"
        }
    }

    var isPro: Bool { self == .strip }
}
