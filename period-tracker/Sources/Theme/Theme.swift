import SwiftUI

/// The only place colours, spacing, radii and type are defined. Plum ink on a pale pink morning; leaf green is the second
/// colour and gold belongs to the fertile days alone.
enum Theme {
    /// The ground of every page.
    static let page = Color(light: 0xFBF2F6, dark: 0x160E18)
    static let card = Color(light: 0xFFFFFF, dark: 0x251A29)
    /// Fields, tracks and tiles inside a card.
    static let well = Color(light: 0xF6E6ED, dark: 0x37283D)
    static let ink = Color(light: 0x3A1530, dark: 0xFDEBF3)
    static let secondary = Color(light: 0x74536A, dark: 0xCFB4C5)
    static let line = Color(light: 0xF0DFE7, dark: 0x3F2F46)

    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Period petals, buttons and chosen things. Buttons take a
    /// deeper cut of it, so that the words on them can be read.
    static let accent = Color(light: deep(AppConfig.accentLight), dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2B0A1B)
    /// The accent as words on a card or a page.
    static let accentInk = Color(light: deep(AppConfig.accentLight), dark: HexColor.mix(AppConfig.accentDark, towards: 0xFFFFFF, by: 0.25))
    static let rose = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Likely days. Not see-through: two of them beside each other would show a seam.
    static let roseSoft = Color(light: HexColor.mix(AppConfig.accentLight, towards: 0xFFFFFF, by: 0.77), dark: HexColor.mix(AppConfig.accentDark, towards: 0x251A29, by: 0.66))
    static let goldSoft = Color(light: 0xFCEBCA, dark: 0x574430)
    /// Words on a period day, and on the likely day of ovulation.
    static let onRose = Color(light: HexColor.contrast(AppConfig.accentLight, 0xFFFFFF) >= 3 ? 0xFFFFFF : 0x2B0A1B, dark: 0x2B0A1B)
    static let onGold = Color(hex: 0x3B2200)
    static let leaf = Color(light: 0x2C7355, dark: 0x8DCFA8)
    static let gold = Color(light: 0xF3B448, dark: 0xF2BE58)
    static let water = Color(light: 0x3C8FC4, dark: 0x86C5EE)
    static let danger = Color(light: 0xB02A36, dark: 0xFF9A9A)
    /// The sheets of the herbarium, and pencil on them.
    static let paper = Color(light: 0xF5ECDC, dark: 0xE9DCC6)
    static let pencil = Color(hex: 0x54392B)

    /// `color`, darker until white words on it have a contrast of 4.5.
    private static func deep(_ color: UInt32) -> UInt32 {
        for step in 0..<20 {
            let darker = HexColor.mix(color, towards: 0x4A0420, by: Double(step) * 0.05)
            if HexColor.contrast(darker, 0xFFFFFF) >= 4.6 { return darker }
        }
        return 0x4A0420
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 28
        /// The left and right margin of every page.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let card: CGFloat = 26
    }

    enum Size {
        static let button: CGFloat = 56
        static let hit: CGFloat = 44
        static let row: CGFloat = 56
        static let tabBar: CGFloat = 62
    }

    /// New York for titles and numbers, the letters of a botany book; San Francisco for everything that is read at length.
    enum Typeface {
        static let display = Font.system(.largeTitle, design: .serif, weight: .semibold)
        static let title = Font.system(.title2, design: .serif, weight: .semibold)
        static let heading = Font.system(.title3, design: .serif, weight: .semibold)
        static let number = Font.system(.title, design: .serif, weight: .semibold)
        static let button = Font.headline
        static let mark = Font.caption.weight(.semibold)
        static let body = Font.body
        static let strong = Font.body.weight(.semibold)
        static let note = Font.subheadline
        static let small = Font.footnote
    }
}
