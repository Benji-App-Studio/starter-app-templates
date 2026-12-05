import AppIntents
import SwiftUI

/// The colors a widget can wear. Drawn as gradients, so the widget ships no images.
enum WidgetStyle: String, AppEnum {
    case paper, evergreen, amber, blush, sky, plum, midnight

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Color"

    static let caseDisplayRepresentations: [WidgetStyle: DisplayRepresentation] = [
        .paper: "Paper",
        .evergreen: "Evergreen",
        .amber: "Amber",
        .blush: "Blush",
        .sky: "Sky",
        .plum: "Plum",
        .midnight: "Midnight",
    ]

    /// Top and bottom of the gradient, as 0xRRGGBB.
    var stops: [UInt32] {
        switch self {
        case .paper: [0xFDF8EC, 0xF8E6BD]
        case .evergreen: [0x26463A, 0x122019]
        case .amber: [0xF3B33D, 0xDB7A12]
        case .blush: [0xF8DAD2, 0xECAEA2]
        case .sky: [0xD6ECF5, 0x9CCBE2]
        case .plum: [0x533A7B, 0x1D1B3D]
        case .midnight: [0x1B2430, 0x0A0E14]
        }
    }

    var lightText: Bool {
        switch self {
        case .evergreen, .amber, .plum, .midnight: true
        case .paper, .blush, .sky: false
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: stops.map(Self.color), startPoint: .top, endPoint: .bottom)
    }

    var ink: Color { lightText ? .white : Self.color(0x1D2B22) }

    private static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
