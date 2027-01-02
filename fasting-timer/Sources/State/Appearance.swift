import SwiftUI

/// The look picked in Me. `system` is the look of the phone, and candlelight while a candle burns.
enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "With the candle"
        case .light: "Always light"
        case .dark: "Always dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
