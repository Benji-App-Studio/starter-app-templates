import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x16112E)
    static let accentSoft = Color(light: 0xEEEAFE, dark: 0x2A2540)
    static let background = Color(light: 0xF6F5FB, dark: 0x111017)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1B24)
    static let raised = Color(light: 0xF0EEF8, dark: 0x262531)
    /// Option rows, text fields and chips: a soft grey fill that sits on white trays and cards.
    static let field = Color(light: 0xF2F1F6, dark: 0x25242F)
    static let ink = Color(light: 0x17161F, dark: 0xEEEDF5)
    static let secondary = Color(light: 0x5E5C6B, dark: 0xA9A7B8)
    static let muted = Color(light: 0x8D8B99, dark: 0x77758A)
    static let hairline = Color(light: 0x17161F, dark: 0xEEEDF5).opacity(0.09)
    /// "Got it" and mastered progress.
    static let success = Color(light: 0x1C9A6B, dark: 0x3CCB93)
    /// "Not quite" and cards still being learned.
    static let warning = Color(light: 0xD98A12, dark: 0xF5B44A)
    static let danger = Color(light: 0xD64545, dark: 0xF07272)
    static let peach = Color(light: 0xFFB38A, dark: 0xE89A72)
    /// The floating "Add cards" capsule and toasts: dark in light mode, light in dark mode.
    static let inverse = Color(light: 0x1E1C2A, dark: 0xF1F0F7)
    static let onInverse = Color(light: 0xFFFFFF, dark: 0x17161F)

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
        static let control: CGFloat = 14
        /// Option rows and plan rows.
        static let row: CGFloat = 18
        static let card: CGFloat = 20
        static let flashcard: CGFloat = 24
        /// The top corners of bottom trays and sheets.
        static let tray: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 52
        static let tap: CGFloat = 44
        static let rowIcon: CGFloat = 40
        /// Option rows in onboarding and sheets.
        static let optionRow: CGFloat = 64
        static let flashcardHeight: CGFloat = 400
    }

    enum Typeface {
        /// Questions and screen headlines: calm and centered, never shouting.
        static let display = Font.system(.title2, weight: .semibold)
        static let title = Font.system(.title3, weight: .semibold)
        /// Big claims on the stat screens, where the number is the point.
        static let statement = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption2, weight: .semibold)
        static let number = Font.system(.largeTitle, design: .rounded, weight: .heavy)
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
