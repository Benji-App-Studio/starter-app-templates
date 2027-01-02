import SwiftUI

/// The light in the room while you breathe. The saved names are older than the titles.
enum Backdrop: String, CaseIterable, Identifiable {
    case dusk, ember, night

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dusk: "As the app"
        case .ember: "Lamp"
        case .night: "Night"
        }
    }

    var ground: Color {
        switch self {
        case .dusk: Theme.page
        case .ember: Color(rgb: 0x2B1D14)
        case .night: Color(rgb: 0x070A09)
        }
    }

    /// Lamp and Night are dark rooms, whatever the look of the app is.
    var colorScheme: ColorScheme? { self == .dusk ? nil : .dark }
}
