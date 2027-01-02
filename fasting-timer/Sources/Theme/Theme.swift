import SwiftUI

/// The only place colours, spacing, radii and type are defined. Two kinds of light make the look: a cool morning in the
/// kitchen, and the same kitchen lit by one honey-coloured candle.
enum Theme {
    /// The ground of every page.
    static let page = Color(light: 0xEEF3F9, dark: 0x1B1426)
    /// Cards, sheets and the tab bar.
    static let card = Color(light: 0xFFFFFF, dark: 0x2A2038)
    /// What floats over cards: the tab bar, the undo bar.
    static let float = Color(light: 0xFFFFFF, dark: 0x3B2E4D)
    /// Fields, tracks and tiles inside a card.
    static let well = Color(light: 0xE5ECF5, dark: 0x3A2E4B)
    static let ink = Color(light: 0x1A2340, dark: 0xFFF3E0)
    static let secondary = Color(light: 0x55607C, dark: 0xC9B8CE)
    /// Small words that stand on the scene itself, where the light changes.
    static let onScene = Color(light: 0x3E4966, dark: 0xF3DFCB)
    static let sceneLink = Color(light: AppConfig.accentLight, dark: 0xFFD79A)
    static let line = Color(light: 0xDAE3EE, dark: 0x43355A)
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons and chosen things.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: HexColor.contrast(AppConfig.accentDark, 0xFFFFFF) >= 3.2 ? 0xFFFFFF : 0x1B1426)
    /// The accent as words on a card or a page.
    static let accentInk = Color(light: AppConfig.accentLight, dark: HexColor.mix(AppConfig.accentDark, towards: 0xFFFFFF, by: 0.45))
    /// Wax and light: what is reached, and days in a row.
    static let honey = Color(light: 0xF3B03C, dark: 0xFFC65C)
    static let honeyInk = Color(light: 0x8A5200, dark: 0xFFD07A)
    static let onHoney = Color(hex: 0x2B1A05)
    static let water = Color(light: 0x3F9AD6, dark: 0x79C2F2)
    static let danger = Color(light: 0xB3302B, dark: 0xFF9286)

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
        /// The top of a page that lies on the table.
        static let panel: CGFloat = 34
    }

    enum Size {
        static let button: CGFloat = 58
        static let hit: CGFloat = 44
        static let row: CGFloat = 58
        static let tabBar: CGFloat = 62
    }

    /// Sora for numbers and titles: its light cut is the time by candlelight. Everything follows the text size of the phone.
    enum Typeface {
        static let time = Font.custom("Sora-Light", size: 52, relativeTo: .largeTitle)
        static let timeUnit = Font.custom("Sora-Light", size: 26, relativeTo: .largeTitle)
        static let display = Font.custom("Sora-SemiBold", size: 32, relativeTo: .largeTitle)
        static let title = Font.custom("Sora-SemiBold", size: 24, relativeTo: .title2)
        static let heading = Font.custom("Sora-SemiBold", size: 17, relativeTo: .headline)
        static let number = Font.custom("Sora-SemiBold", size: 21, relativeTo: .title3)
        static let button = Font.custom("Sora-SemiBold", size: 17, relativeTo: .headline)
        static let mark = Font.custom("Sora-SemiBold", size: 12, relativeTo: .caption)
        static let body = Font.body
        static let strong = Font.body.weight(.semibold)
        static let note = Font.subheadline
        static let small = Font.footnote
        /// Pages that must fit without scrolling stop growing here.
        static let limit = DynamicTypeSize.accessibility1
    }
}
