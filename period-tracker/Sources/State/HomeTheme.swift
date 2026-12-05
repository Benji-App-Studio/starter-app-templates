import SwiftUI

/// The backdrop behind the Today header, picked in onboarding and in Settings. Each theme keeps the
/// hero text readable on its own colours, in light and dark.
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
        case .blossom: Color(light: 0xFFD9E3, dark: 0x4A2233)
        case .meadow: Color(light: 0xD7ECFA, dark: 0x1E3346)
        case .dusk: Color(light: 0x2C2254, dark: 0x1D1638)
        }
    }

    var bottom: Color {
        switch self {
        case .blossom: Color(light: 0xFFF7F8, dark: 0x140F16)
        case .meadow: Color(light: 0xFBF3CF, dark: 0x1E2A1A)
        case .dusk: Color(light: 0x5B4A9A, dark: 0x332A5C)
        }
    }

    /// Hero headline colour on this backdrop.
    var ink: Color {
        switch self {
        case .blossom, .meadow: Theme.indigo
        case .dusk: Color(hex: 0xF4EEFF)
        }
    }

    /// Smaller lines under the hero.
    var subInk: Color {
        switch self {
        case .blossom, .meadow: Theme.indigo.opacity(0.8)
        case .dusk: Color(hex: 0xDCD2FA)
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: [top, bottom], startPoint: .top, endPoint: .bottom)
    }
}
