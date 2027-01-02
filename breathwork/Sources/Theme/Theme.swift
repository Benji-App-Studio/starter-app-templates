import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// The world is an instrument maker's room: green-grey paper, walnut, brass, oxblood leather.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Oxblood.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// White or dark brown, so that the words on a button can be read with every accent.
    static let onAccent = Color(light: Readable.on(AppConfig.accentLight, 0xFFFFFF, or: 0x2A0F08),
                                dark: Readable.on(AppConfig.accentDark, 0x2A0F08, or: 0xFFFFFF))

    static let page = Color(light: 0xE8EEE9, dark: 0x0F1A18)
    static let surface = Color(light: 0xFBFCF9, dark: 0x1A2926)
    /// Chips and fields sit on this.
    static let sunk = Color(light: 0xE3EAE4, dark: 0x263833)
    static let ink = Color(light: 0x15241F, dark: 0xEEF3EC)
    static let secondary = Color(light: 0x46584F, dark: 0xB2C2B8)
    static let hairline = Color(light: 0x15241F, dark: 0xEEF3EC).opacity(0.1)
    static let danger = Color(light: 0xB3261E, dark: 0xF58D82)
    static let brass = Color(light: 0xC2923A, dark: 0xD9B25F)
    static let brassEdge = Color(light: 0x8A6420, dark: 0x8F6E2C)

    /// The thick card of the book and of a session's ticket, and what you see through its holes.
    static let card = Color(light: 0xF0DFBC, dark: 0xCDB98F)
    static let cardEdge = Color(light: 0xCDB484, dark: 0x9C8759)
    static let cardInk = Color(rgb: 0x3A2C17)
    static let hole = Color(light: 0x2B3A33, dark: 0x0F1A18)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 12
        static let control: CGFloat = 16
        static let card: CGFloat = 22
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// Smallest tap target.
        static let tap: CGFloat = 44
    }

    enum Typeface {
        /// The word in the player and the first page.
        static let hero = Font.system(.largeTitle, weight: .bold).width(.expanded)
        static let display = Font.system(.title, weight: .bold).width(.expanded)
        static let title = Font.system(.title2, weight: .bold)
        static let title3 = Font.system(.title3, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
    }

    /// Upper text size inside fixed shapes: the week, chips, the plan tiles.
    static let denseTypeLimit = DynamicTypeSize.xxxLarge
    /// Upper text size of a whole page. Set it again on every cover and sheet.
    static let pageTypeLimit = DynamicTypeSize.accessibility3
}
