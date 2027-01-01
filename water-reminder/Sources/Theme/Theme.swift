import SwiftUI

/// The only place colours, spacing, radii and type are defined. Three things make the look: air, water and ink.
/// The water takes its colour from the accent in `Config/App.xcconfig` (see `WaterColors`).
enum Theme {
    /// The space above the water, and the ground of every page.
    static let air = Color(light: 0xEAF5F8, dark: 0x07151E)
    /// Cards, sheets and the shelf with the cups.
    static let card = Color(light: 0xFFFFFF, dark: 0x10242F)
    /// Fields, tracks and tiles inside a card.
    static let well = Color(light: 0xE4EFF3, dark: 0x1B3542)
    static let ink = Color(light: 0x0B2A38, dark: 0xEAF6FA)
    static let secondary = Color(light: 0x49646F, dark: 0xA3BCC7)
    static let line = Color(light: 0xD6E5EA, dark: 0x24404D)
    /// The brand as it is read on a card: links, chosen things, amounts.
    static let accent = Color(light: WaterColors.readable(AppConfig.accentLight, ratio: 4.8),
                              dark: HexColor.mix(AppConfig.accentDark, towards: 0xFFFFFF, by: 0.25))
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x07151E)
    /// The red of the swim ring: streaks and what is running.
    static let ring = Color(light: 0xCF3F27, dark: 0xFF8369)
    static let danger = Color(light: 0xB9301F, dark: 0xFF8A78)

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
        static let tile: CGFloat = 16
        static let card: CGFloat = 26
    }

    enum Size {
        static let button: CGFloat = 58
        static let hit: CGFloat = 44
        static let row: CGFloat = 58
        static let tabBar: CGFloat = 62
    }

    /// Numbers and titles are wide, like the print on a measuring glass. All of it follows the text size of the phone.
    enum Typeface {
        static let amount = Font.system(.largeTitle, weight: .heavy).width(.expanded).scaled(by: 1.3)
        static let display = Font.system(.largeTitle, weight: .heavy).width(.expanded).scaled(by: 0.94)
        static let title = Font.system(.title2, weight: .heavy).width(.expanded)
        static let heading = Font.system(.headline, weight: .bold).width(.expanded)
        static let number = Font.system(.title3, weight: .bold).width(.expanded)
        static let button = Font.system(.headline, weight: .bold)
        static let body = Font.body
        static let strong = Font.body.weight(.semibold)
        static let note = Font.subheadline
        static let small = Font.footnote
        static let mark = Font.system(.caption, weight: .bold).width(.expanded)
        /// Pages that must fit without scrolling stop growing here.
        static let limit = DynamicTypeSize.accessibility1
    }
}
