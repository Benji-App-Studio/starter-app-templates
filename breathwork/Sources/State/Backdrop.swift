import SwiftUI

/// The player's background.
enum Backdrop: String, CaseIterable, Identifiable {
    case dusk, ember, night

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dusk: "Dusk"
        case .ember: "Ember"
        case .night: "Night"
        }
    }

    var colors: [Color] {
        switch self {
        case .dusk: [Theme.Dusk.top, Theme.Dusk.middle, Theme.Dusk.low]
        case .ember: [Color(rgb: 0x2A0F2E), Color(rgb: 0x8A2E4E), Color(rgb: 0xE0663F)]
        case .night: [Color(rgb: 0x05040C), Color(rgb: 0x0E0A24), Color(rgb: 0x1A1236)]
        }
    }
}
