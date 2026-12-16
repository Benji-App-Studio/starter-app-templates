import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// The page is warm paper, the chrome is quiet, and the art carries the color.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1F120C)
    /// A tint of the accent for selected chips, the active tab capsule and soft buttons.
    static let accentSoft = Color(light: 0xFBE5DC, dark: 0x4A251A)
    static let background = Color(light: 0xFAF6EF, dark: 0x15130F)
    static let surface = Color(light: 0xFFFFFF, dark: 0x211E19)
    /// One step darker than the background: the canvas desk and grouped sheets.
    static let well = Color(light: 0xEFE9DF, dark: 0x0E0D0A)
    static let ink = Color(light: 0x1F1A17, dark: 0xF1ECE4)
    static let secondary = Color(light: 0x62594F, dark: 0xB0A698)
    static let muted = Color(light: 0x958B7F, dark: 0x7B7266)
    static let hairline = Color(light: 0x1F1A17, dark: 0xF1ECE4).opacity(0.10)
    static let gold = Color(light: 0xE0A21B, dark: 0xF2BE4A)
    /// The sheet a page is printed on. White in both appearances so the art reads the same.
    static let paper = Color.white
    /// Text and line work drawn on the paper.
    static let paperInk = Color(hex: 0x1F1A17)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let control: CGFloat = 14
        static let card: CGFloat = 20
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 50
        /// Narrowest a centred pill gets, so a short label like "Next" still reads as the main action.
        static let pill: CGFloat = 200
        /// The paywall's call to action carries a price, so it is wider.
        static let widePill: CGFloat = 280
        /// Smallest tap target.
        static let tap: CGFloat = 44
        static let swatch: CGFloat = 30
        static let toolIcon: CGFloat = 22
    }

    enum Typeface {
        /// Titles are set in a medium weight: the art carries the weight on these pages, not the type.
        static let display = Font.system(.title, design: .rounded, weight: .semibold)
        static let title = Font.system(.title2, design: .rounded, weight: .semibold)
        static let section = Font.system(.title3, design: .rounded, weight: .medium)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let kicker = Font.system(.caption, design: .rounded, weight: .semibold)
    }
}
