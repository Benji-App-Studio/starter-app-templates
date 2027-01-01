import SwiftUI

/// The eight inks a habit can be printed in. The raw values are stored with each habit.
nonisolated enum HabitColor: Int, CaseIterable, Identifiable, Sendable {
    case coral, butter, mint, sky, lavender, peach, rose, teal

    var id: Int { rawValue }

    /// The ink as 0xRRGGBB. It is the same on light and on dark paper.
    var hex: UInt32 {
        switch self {
        case .coral: 0xEE483A
        case .butter: 0xFFC400
        case .mint: 0x009A62
        case .sky: 0x0E7AD1
        case .lavender: 0x8364D0
        case .peach: 0xFF702C
        case .rose: 0xFF5682
        case .teal: 0x008C90
        }
    }

    @MainActor var ink: Color { Color(light: hex, dark: hex) }

    /// Glyphs and numbers on a full dot of this ink.
    @MainActor var onInk: Color {
        switch self {
        case .butter, .peach, .rose: Color(light: 0x20223F, dark: 0x20223F)
        default: Color(light: 0xFFFFFF, dark: 0xFFFFFF)
        }
    }

    var name: String {
        switch self {
        case .coral: "Red"
        case .butter: "Yellow"
        case .mint: "Green"
        case .sky: "Blue"
        case .lavender: "Violet"
        case .peach: "Orange"
        case .rose: "Pink"
        case .teal: "Teal"
        }
    }

    /// The inks that stand well behind this one, one after the other on new sheets.
    var grounds: [HabitColor] {
        switch self {
        case .coral: [.butter, .teal, .sky, .rose]
        case .butter: [.lavender, .coral, .teal, .sky]
        case .mint: [.butter, .rose, .lavender, .peach]
        case .sky: [.butter, .rose, .peach, .coral]
        case .lavender: [.peach, .butter, .mint, .rose]
        case .peach: [.teal, .lavender, .sky, .butter]
        case .rose: [.butter, .sky, .teal, .lavender]
        case .teal: [.rose, .butter, .peach, .lavender]
        }
    }

    static func of(_ index: Int) -> HabitColor {
        HabitColor(rawValue: index) ?? .coral
    }
}
