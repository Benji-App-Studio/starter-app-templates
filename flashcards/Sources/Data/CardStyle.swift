import SwiftUI

/// Card face presets in deck settings. Classic is free; the rest come with Pro.
enum CardStyle: String, CaseIterable, Identifiable {
    case classic, paper, lilac, night

    var id: String { rawValue }

    var title: String {
        switch self {
        case .classic: "Classic"
        case .paper: "Paper"
        case .lilac: "Lilac"
        case .night: "Night"
        }
    }

    var background: Color {
        switch self {
        case .classic: Theme.surface
        case .paper: Color(light: 0xFBF6EA, dark: 0x2A261D)
        case .lilac: Theme.accentSoft
        case .night: Color(light: 0x23213A, dark: 0x0B0A12)
        }
    }

    var ink: Color {
        self == .night ? Color(light: 0xF1EFFF, dark: 0xEDEBFA) : Theme.ink
    }

    var isPro: Bool { self != .classic }
}
