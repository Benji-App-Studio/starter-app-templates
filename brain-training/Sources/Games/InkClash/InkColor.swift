import SwiftUI

/// The inks in Ink Clash. Bright enough to read on the midnight board in both appearances, and far
/// apart in hue so no two are confused.
enum InkColor: Int, CaseIterable, Sendable {
    case red, blue, green, yellow, purple, orange

    var name: String {
        switch self {
        case .red: "RED"
        case .blue: "BLUE"
        case .green: "GREEN"
        case .yellow: "YELLOW"
        case .purple: "PURPLE"
        case .orange: "ORANGE"
        }
    }

    var color: Color {
        switch self {
        case .red: Color(light: 0xFF5A5F, dark: 0xFF5A5F)
        case .blue: Color(light: 0x4C8DFF, dark: 0x4C8DFF)
        case .green: Color(light: 0x34D399, dark: 0x34D399)
        case .yellow: Color(light: 0xFFD43B, dark: 0xFFD43B)
        case .purple: Color(light: 0xB98BFF, dark: 0xB98BFF)
        case .orange: Color(light: 0xFF9F43, dark: 0xFF9F43)
        }
    }
}
