import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x0E1A16)
    static let background = Color(light: 0xF5F5F2, dark: 0x111312)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1B1E1C)
    static let ink = Color(light: 0x161A18, dark: 0xECEFEC)
    static let secondary = Color(light: 0x5C625F, dark: 0xA4ABA7)
    static let muted = Color(light: 0x8C928F, dark: 0x737A76)
    static let hairline = Color(light: 0x161A18, dark: 0xECEFEC).opacity(0.09)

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
        static let control: CGFloat = 12
        static let card: CGFloat = 20
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .default, weight: .semibold)
        static let title = Font.system(.title2, design: .default, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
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
