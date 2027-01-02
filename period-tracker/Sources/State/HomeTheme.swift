import SwiftUI

/// The sky behind the flower. In the dark look each one is a night.
enum HomeTheme: String, CaseIterable, Identifiable, Sendable {
    case blossom, meadow, dusk

    var id: String { rawValue }
    var title: String {
        switch self {
        case .blossom: "Blossom"
        case .meadow: "Meadow"
        case .dusk: "Dusk"
        }
    }

    var top: Color {
        switch self {
        case .blossom: Color(light: 0xFFD3E0, dark: 0x3A1B2E)
        case .meadow: Color(light: 0xBFE1F7, dark: 0x132A3E)
        case .dusk: Color(light: 0xCDC3F6, dark: 0x1C1540)
        }
    }
    var bottom: Color {
        switch self {
        case .blossom: Color(light: 0xFFF3EC, dark: 0x1E1020)
        case .meadow: Color(light: 0xFDF6D8, dark: 0x12211F)
        case .dusk: Color(light: 0xFFDFCF, dark: 0x35214B)
        }
    }
    /// Two hills far away, the nearer one last.
    var hills: (Color, Color) {
        switch self {
        case .blossom: (Color(light: 0xF9C3D2, dark: 0x351A31), Color(light: 0xF0AFC4, dark: 0x2B1428))
        case .meadow: (Color(light: 0xCFE5B4, dark: 0x17332C), Color(light: 0xB3D596, dark: 0x122822))
        case .dusk: (Color(light: 0xE4BBDD, dark: 0x2C1C4F), Color(light: 0xCDA2D2, dark: 0x221541))
        }
    }
}
