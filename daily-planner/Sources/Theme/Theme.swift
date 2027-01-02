import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// The live accent is the app color the person picked (`AppModel.themeColor`), applied as `.tint`;
/// views read it with `.tint` so a new pick recolors everything at once.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). The default app color.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Words on a button in the app color: white on the strong light tints, dark on the pale dark ones.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x14162A)
    static let rope = Color(light: 0xF6E7CB, dark: 0xCDB994)
    static let ropeEdge = Color(light: 0xB08F5E, dark: 0x6F5B3C)
    static let wood = Color(light: 0xE0B478, dark: 0xB88B55)
    static let woodEdge = Color(light: 0x8F6433, dark: 0x5C3F20)
    static let steel = Color(light: 0x8C93A6, dark: 0xA7ADBF)
    static let bird = Color(light: 0x5B76B5, dark: 0x9DB2E6)
    static let birdWing = Color(light: 0x3F568F, dark: 0x6D84C0)
    static let birdBelly = Color(light: 0xF4E3CE, dark: 0xE9DCCB)
    static let clothShadow = Color(light: 0x23315E, dark: 0x000000).opacity(0.18)
    /// The ground of the pages that are not the line: soft morning air.
    static let background = Color(light: 0xEAF1F5, dark: 0x14172B)
    static let surface = Color(light: 0xFFFDF8, dark: 0x21253F)
    /// Chips and fields sit on this.
    static let sunk = Color(light: 0xE9EBEF, dark: 0x303554)
    static let ink = Color(light: 0x23274A, dark: 0xF1EEF8)
    static let secondary = Color(light: 0x555A7A, dark: 0xB4B6D0)
    static let muted = Color(light: 0x6C7191, dark: 0x9A9DBB)
    static let hairline = Color(light: 0x23274A, dark: 0xF1EEF8).opacity(0.1)
    static let danger = Color(light: 0xB8352A, dark: 0xF58D82)
    static let linen = Color(light: 0xFFFBF2, dark: 0x3A3F5E)
    static let linenFold = Color(light: 0xE9DFCF, dark: 0x2D3150)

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
        static let primaryButton: CGFloat = 54
        /// Minimum hit target.
        static let target: CGFloat = 44
        /// The wheels at the two sides of the line.
        static let pulley: CGFloat = 9
        /// What hangs on the line keeps clear of the rope that runs down at the sides.
        static let ropeInset: CGFloat = 44
        /// Lumi on the rope.
        static let walker: CGFloat = 52
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title, design: .rounded, weight: .bold)
        static let title2 = Font.system(.title2, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let subheadline = Font.system(.subheadline)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption2, weight: .medium)
    }

    /// Upper text size inside fixed shapes: the week, chips, steppers.
    static let denseTypeLimit = DynamicTypeSize.xxxLarge
    /// Upper text size of a whole page. Set it again on every cover and sheet.
    static let pageTypeLimit = DynamicTypeSize.accessibility3
}
