import Foundation

/// The brushes the canvas can paint with. Two are free; the rest come with the subscription.
enum BrushKind: String, CaseIterable, Identifiable, Sendable {
    case marker, pencil, watercolor, airbrush, glitter, halftone, neon, spray

    var id: String { rawValue }

    var title: String {
        switch self {
        case .marker: "Marker"
        case .pencil: "Pencil"
        case .watercolor: "Watercolor"
        case .airbrush: "Airbrush"
        case .glitter: "Glitter"
        case .halftone: "Halftone"
        case .neon: "Neon"
        case .spray: "Spray"
        }
    }

    var isFree: Bool { self == .marker || self == .pencil }

    static let premium = allCases.filter { !$0.isFree }

    /// Opacity the brush starts with when it is picked.
    var defaultOpacity: Double {
        switch self {
        case .marker, .glitter, .halftone, .neon, .spray: 1
        case .pencil: 0.9
        case .watercolor: 0.55
        case .airbrush: 0.7
        }
    }

    /// Slider position (0 to 1) the brush starts with.
    var defaultSize: Double {
        switch self {
        case .pencil: 0.12
        case .marker, .neon: 0.3
        case .watercolor, .airbrush, .spray: 0.45
        case .glitter, .halftone: 0.4
        }
    }
}
