import SwiftUI

/// The three looks a shared infographic can take. Fixed colours: the card is rendered to an image,
/// so it looks the same whatever the phone's appearance.
enum InfographicStyle: String, CaseIterable, Identifiable {
    case paper, meadow, night

    var id: Self { self }

    var title: String {
        switch self {
        case .paper: "Paper"
        case .meadow: "Meadow"
        case .night: "Night"
        }
    }

    var background: Color {
        switch self {
        case .paper: Color(light: 0xFAF5EC, dark: 0xFAF5EC)
        case .meadow: Color(light: 0xDFEEE5, dark: 0xDFEEE5)
        case .night: Color(light: 0x2B2118, dark: 0x2B2118)
        }
    }

    /// The fill behind each number row.
    var row: Color {
        switch self {
        case .paper, .meadow: Color(light: 0xFFFFFF, dark: 0xFFFFFF)
        case .night: Color(light: 0x3A2F25, dark: 0x3A2F25)
        }
    }

    var ink: Color {
        switch self {
        case .paper: Color(light: 0x2B2118, dark: 0x2B2118)
        case .meadow: Color(light: 0x1E3A2B, dark: 0x1E3A2B)
        case .night: Color(light: 0xF8F1E4, dark: 0xF8F1E4)
        }
    }

    var muted: Color {
        switch self {
        case .paper: Color(light: 0x6F6254, dark: 0x6F6254)
        case .meadow: Color(light: 0x4C6A59, dark: 0x4C6A59)
        case .night: Color(light: 0xCDBFAB, dark: 0xCDBFAB)
        }
    }

    /// Stars and the app name. Paper takes the theme's accent, so it follows the reader's palette.
    func highlight(accent: Color) -> Color {
        switch self {
        case .paper: accent
        case .meadow: Color(light: 0x2F6E52, dark: 0x2F6E52)
        case .night: Color(light: 0xF0B755, dark: 0xF0B755)
        }
    }

    var star: Color {
        switch self {
        case .paper, .meadow: Color(light: 0xD99A0B, dark: 0xD99A0B)
        case .night: Color(light: 0xF0B755, dark: 0xF0B755)
        }
    }
}
