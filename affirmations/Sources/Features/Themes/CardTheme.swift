import SwiftUI

/// How a card looks: what is behind the words, the typeface and the text color.
struct CardTheme: Identifiable, Hashable {
    let id: String
    let name: String
    let background: CardBackground
    let font: CardFont
    /// White words (over photos and dark colors) or forest ink (over pale ones).
    let lightText: Bool
    var uppercase = false
    /// A dark veil over a photo so the words stay readable. 0 for none.
    var scrim: Double = 0
    var isFree = false
    var tags: Set<ThemeTag> = []

    var textColor: Color { lightText ? .white : Color(hex: 0x1D2B22) }
}

enum CardBackground: Hashable {
    /// An image set in the asset catalog, with a "-thumb" twin for grids.
    case image(String)
    /// Top to bottom, as 0xRRGGBB.
    case gradient([UInt32])
}

enum ThemeTag: String, CaseIterable, Identifiable {
    case photos, colors, dark, seasonal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .photos: "Photos"
        case .colors: "Colors"
        case .dark: "Dark"
        case .seasonal: "Seasonal"
        }
    }
}
