import SwiftUI

/// The eight pastel colors a habit can take. A card sits on `tint`, turns `fill` once done, and its
/// gauge, calendar and grid marks use `solid`. Dark mode keeps the hue as a glow on the plum surface.
nonisolated enum HabitColor: Int, CaseIterable, Identifiable, Sendable {
    case coral, butter, mint, sky, lavender, peach, rose, teal

    var id: Int { rawValue }

    private var hex: (tint: UInt32, fill: UInt32, solid: UInt32) {
        switch self {
        case .coral: (0xFFE6E0, 0xFFC2B6, 0xEF7660)
        case .butter: (0xFFF4D4, 0xFFE39A, 0xDDA21E)
        case .mint: (0xE0F6E8, 0xB2E8C6, 0x3FAE6E)
        case .sky: (0xDFF0FC, 0xB4DBF6, 0x3E96D6)
        case .lavender: (0xEEE7FB, 0xD3C3F5, 0x8A6DDB)
        case .peach: (0xFFEBDA, 0xFFCFA6, 0xE58D3C)
        case .rose: (0xFCE3ED, 0xF6BCD3, 0xD9608F)
        case .teal: (0xDBF4F2, 0xA6E2DC, 0x2A9F94)
        }
    }

    /// The card background before the habit is done.
    @MainActor var tint: Color { Color(light: hex.tint, dark: hex.solid, darkOpacity: 0.16) }
    /// The card background once the habit is done for the day.
    @MainActor var fill: Color { Color(light: hex.fill, dark: hex.solid, darkOpacity: 0.42) }
    /// Rings, calendar marks, grid squares and icons in charts.
    @MainActor var solid: Color { Color(light: hex.solid, dark: hex.solid) }

    var name: String {
        switch self {
        case .coral: "Coral"
        case .butter: "Butter"
        case .mint: "Mint"
        case .sky: "Sky"
        case .lavender: "Lavender"
        case .peach: "Peach"
        case .rose: "Rose"
        case .teal: "Teal"
        }
    }

    static func of(_ index: Int) -> HabitColor {
        HabitColor(rawValue: index) ?? .coral
    }
}
