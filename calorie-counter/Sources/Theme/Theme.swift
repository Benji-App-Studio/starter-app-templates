import SwiftUI

/// The only place colors, spacing, radii and type are defined. BiteCount is Berry's kitchen table: a
/// checked cloth, a white plate, dark berry lines around everything drawn, and quiet cards below.
/// Light and dark are designed together.
enum Theme {
    /// Strawberry: picked things, progress, Berry's color. Set in `Config/App.xcconfig`.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Strawberry dark enough for small words.
    static let accentInk = Color(light: 0xC23A4B, dark: 0xFF9AA0)
    /// The page under the cards.
    static let page = Color(light: 0xFBF5F3, dark: 0x181019)
    static let card = Color(light: 0xFFFFFF, dark: 0x281C2A)
    /// Fields and quiet tiles that lie on a card.
    static let inset = Color(light: 0xF7EFEE, dark: 0x362839)
    static let ink = Color(light: 0x3A1832, dark: 0xFBEFF3)
    static let body = Color(light: 0x5D4156, dark: 0xDCC9D6)
    static let muted = Color(light: 0x7D6577, dark: 0xB19DAD)
    static let button = Color(light: 0x3A1832, dark: 0xFBEFF3)
    static let onButton = Color(light: 0xFFFFFF, dark: 0x2A1426)
    static let hairline = Color(light: 0xEFE3E3, dark: 0x3D2D40)
    static let track = Color(light: 0xF2E7E7, dark: 0x3F2F43)
    /// A picked answer or plan, behind dark words.
    static let picked = Color(light: 0xFFE9E5, dark: 0x54303A)

    static let cloth = Color(light: 0xFFE6E0, dark: 0x412A3F)
    static let clothStripe = Color(light: 0xFFC9BF, dark: 0x6B3A4C).opacity(0.42)
    static let plate = Color(light: 0xFFFFFF, dark: 0xF6EBEE)
    static let plateRim = Color(light: 0xEFE1E5, dark: 0xDCC9D2)
    /// The dark line around everything drawn. The same in both looks: the plate stays light.
    static let line = Color(hex: 0x4A1F40)
    /// The line of the water glass, which stands on a card.
    static let glassLine = Color(light: 0x4A1F40, dark: 0xE9D3DF)
    /// Words on the plate. The same in both looks.
    static let plateInk = Color(hex: 0x3A1832)

    static let carbs = Color(light: 0xF0B429, dark: 0xFFD25A)
    static let protein = Color(light: 0xC2325F, dark: 0xF0759B)
    static let fat = Color(light: 0x2FA293, dark: 0x5CCDBC)
    static let fiber = Color(light: 0x6AA84F, dark: 0x93CC78)
    static let water = Color(light: 0x6FBDF0, dark: 0x7CC6F2)
    static let leaf = Color(light: 0x3F8F46, dark: 0x8ED08A)
    /// Delete, and a value that can't be saved.
    static let alert = Color(light: 0xB3261E, dark: 0xFF9C92)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        /// Screen side margin.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let tile: CGFloat = 16
        static let card: CGFloat = 24
        static let sheet: CGFloat = 32
    }

    enum Size {
        static let button: CGFloat = 56
        static let option: CGFloat = 56
        static let target: CGFloat = 44
    }

    /// One family, two voices: heavy rounded for titles and numbers, regular rounded for the rest.
    /// Every face scales with Dynamic Type.
    enum Typeface {
        static let hero = Font.system(.largeTitle, design: .rounded).weight(.heavy)
        static let title = Font.system(.title, design: .rounded).weight(.heavy)
        static let heading = Font.system(.title3, design: .rounded).weight(.heavy)
        static let lead = Font.system(.title3, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let strong = Font.system(.body, design: .rounded).weight(.semibold)
        static let callout = Font.system(.callout, design: .rounded)
        static let calloutStrong = Font.system(.callout, design: .rounded).weight(.semibold)
        static let footnote = Font.system(.footnote, design: .rounded)
        static let caption = Font.system(.caption, design: .rounded).weight(.semibold)
        static let button = Font.system(.headline, design: .rounded).weight(.bold)
        static let number = Font.system(.title2, design: .rounded).weight(.heavy).monospacedDigit()
        static let bigNumber = Font.system(.largeTitle, design: .rounded).weight(.black).monospacedDigit()
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    nonisolated convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
