import SwiftUI

/// Paper colours for the collage sheet. Ink is the caption colour that reads on each.
enum CollagePaper: String, CaseIterable, Identifiable {
    case cream, white, ink, tomato, mint, sky

    var id: String { rawValue }

    var title: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .cream: Color(red: 0.96, green: 0.93, blue: 0.86)
        case .white: Color(red: 0.99, green: 0.99, blue: 0.98)
        case .ink: Color(red: 0.09, green: 0.09, blue: 0.09)
        case .tomato: Color(red: 0.85, green: 0.28, blue: 0.17)
        case .mint: Color(red: 0.66, green: 0.84, blue: 0.75)
        case .sky: Color(red: 0.64, green: 0.78, blue: 0.90)
        }
    }

    var ink: Color {
        switch self {
        case .ink, .tomato: Color(red: 0.98, green: 0.96, blue: 0.92)
        default: Color(red: 0.12, green: 0.11, blue: 0.10)
        }
    }

    /// Fill for a slot still waiting for a photo.
    var emptySlot: Color { ink.opacity(0.1) }
}
