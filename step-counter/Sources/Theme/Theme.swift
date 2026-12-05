import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together:
/// a warm paper day and a deep ink night, with a sunrise-orange accent.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1A0D05)
    static let accentSoft = Color(light: 0xFCE7DB, dark: 0x3A2318)
    static let mint = Color(light: 0x1C9A83, dark: 0x4FD1B5)
    static let mintSoft = Color(light: 0xDDF3EE, dark: 0x163A33)
    static let background = Color(light: 0xF6F4F0, dark: 0x0E1018)
    static let surface = Color(light: 0xFFFFFF, dark: 0x191C26)
    static let raised = Color(light: 0xEFECE6, dark: 0x232735)
    static let ink = Color(light: 0x1A1C24, dark: 0xEEF0F5)
    static let secondary = Color(light: 0x5B5F6C, dark: 0xA7ABBA)
    static let muted = Color(light: 0x7E8290, dark: 0x7A7E8E)
    static let hairline = Color(light: 0x1A1C24, dark: 0xEEF0F5).opacity(0.09)
    static let track = Color(light: 0x1A1C24, dark: 0xEEF0F5).opacity(0.08)
    static let danger = Color(light: 0xC8372D, dark: 0xFF6B5E)

    /// One color per metric, used by chips, charts and goal bars.
    enum Metric {
        static let steps = Theme.accent
        static let calories = Color(light: 0xD8435F, dark: 0xFF7090)
        static let distance = Color(light: 0x2D74D6, dark: 0x66A6FF)
        static let minutes = Theme.mint
        static let floors = Color(light: 0x7B52D6, dark: 0xA98BFF)
        static let weight = Color(light: 0x2E8C5A, dark: 0x5FCB8E)
    }

    /// Award tiers, from first steps to the rarest badges.
    enum Tier {
        static let bronze = Color(light: 0xC27A45, dark: 0xE09A64)
        static let silver = Color(light: 0x7D8796, dark: 0xB4BDCA)
        static let gold = Color(light: 0xD39A12, dark: 0xF2C14E)
        static let mint = Theme.mint
        static let locked = Color(light: 0xD9D5CE, dark: 0x2C3040)
    }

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
        /// Pill buttons are fully rounded.
        static let pill: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// Smallest tap target.
        static let tap: CGFloat = 44
        static let avatar: CGFloat = 40
        static let ring: CGFloat = 232
        static let ringLine: CGFloat = 20
        static let badge: CGFloat = 76
        static let mascotHero: CGFloat = 220
        static let mascotSmall: CGFloat = 96
        static let chart: CGFloat = 200
        static let iconTile: CGFloat = 36
    }

    enum Typeface {
        static let hero = Font.system(size: 56, weight: .bold, design: .rounded)
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption, design: .rounded, weight: .semibold)
        static let number = Font.system(.title3, design: .rounded, weight: .bold)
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
