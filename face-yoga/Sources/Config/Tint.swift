import SwiftUI

/// The soft washes behind cards and thumbnails. Content picks one by name; the colours live here.
enum Tint: String, CaseIterable, Sendable {
    case peach, sage, butter, blush, sky

    var color: Color {
        switch self {
        case .peach: Color(light: 0xF8E4DB, dark: 0x3A261F)
        case .sage: Color(light: 0xE3EEE4, dark: 0x1F2D24)
        case .butter: Color(light: 0xFBEFD3, dark: 0x362B14)
        case .blush: Color(light: 0xF6DDE0, dark: 0x3A2226)
        case .sky: Color(light: 0xDDEAF1, dark: 0x1D2B33)
        }
    }

    /// A stronger tone of the same hue for icons on the wash.
    var ink: Color {
        switch self {
        case .peach: Color(light: 0xA9482F, dark: 0xF0A38C)
        case .sage: Color(light: 0x3F6B4B, dark: 0x9CC8A7)
        case .butter: Color(light: 0x8A5E0A, dark: 0xF0C56B)
        case .blush: Color(light: 0xA3475A, dark: 0xF0A3B1)
        case .sky: Color(light: 0x2F6480, dark: 0x93C4DC)
        }
    }
}
