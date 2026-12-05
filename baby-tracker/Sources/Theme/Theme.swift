import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// Nestling's world: an oat-paper nursery, plum ink, a deep teal for actions and apricot for running timers.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Deep teal: buttons, selection, the "+" circles.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x10201E)
    /// Apricot: a timer that is running, the trial call to action.
    static let apricot = Color(light: 0xD96D40, dark: 0xF09A72)
    static let onApricot = Color(light: 0xFFFFFF, dark: 0x2A140A)
    static let apricotSoft = Color(light: 0xFBE3D3, dark: 0x3A2419)
    static let background = Color(light: 0xF6F0E6, dark: 0x16131A)
    static let surface = Color(light: 0xFFFDF9, dark: 0x221E27)
    static let raised = Color(light: 0xEFE7DA, dark: 0x2C2732)
    /// A warm disc behind large line-art icons; it stays light in dark mode so the dark ink lines still read.
    static let artBackdrop = Color(light: 0xEFE7DA, dark: 0xE9E1D3)
    static let ink = Color(light: 0x2B2440, dark: 0xF0EBF5)
    static let secondary = Color(light: 0x645D74, dark: 0xB4ADC0)
    static let muted = Color(light: 0x8A8498, dark: 0x8A8396)
    static let hairline = Color(light: 0x2B2440, dark: 0xF0EBF5).opacity(0.1)
    static let destructive = Color(light: 0xC2413B, dark: 0xF07B72)
    static let success = Color(light: 0x3E8E5E, dark: 0x7FCB98)

    /// Card header tints, one per activity family. Soft in light, deep and muted in dark.
    enum Tint {
        static let feed = Color(light: 0xF7E3A3, dark: 0x4A3F1E)
        static let pump = Color(light: 0xF6CFC5, dark: 0x4B2C29)
        static let diaper = Color(light: 0xEADCC6, dark: 0x3F3527)
        static let sleep = Color(light: 0xCFE2F2, dark: 0x22364A)
        static let routine = Color(light: 0xDCD2F3, dark: 0x352D4D)
        static let firsts = Color(light: 0xC7E7DF, dark: 0x1F3F38)
        static let growth = Color(light: 0xD6E8C4, dark: 0x2D3F23)
        static let health = Color(light: 0xE6D5F1, dark: 0x3C2C47)
        static let hydration = Color(light: 0xCDE6F0, dark: 0x1E3A45)
        static let nutrition = Color(light: 0xF7E3A3, dark: 0x4A3F1E)
        static let mood = Color(light: 0xD6E8C4, dark: 0x2D3F23)
        static let journal = Color(light: 0xEADCC6, dark: 0x3F3527)
    }

    nonisolated enum Spacing {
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
        static let card: CGFloat = 22
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        static let plusButton: CGFloat = 34
        static let rowIcon: CGFloat = 36
        static let choice: CGFloat = 64
        static let minTap: CGFloat = 44
    }

    /// Serif (New York) for titles and numbers that matter; SF for everything people read quickly.
    enum Typeface {
        static let display = Font.system(.largeTitle, design: .serif, weight: .semibold)
        static let title = Font.system(.title2, design: .serif, weight: .semibold)
        static let cardTitle = Font.system(.title3, design: .serif, weight: .semibold)
        static let timer = Font.system(.largeTitle, design: .serif, weight: .medium).monospacedDigit()
        static let metric = Font.system(.title2, design: .serif, weight: .semibold).monospacedDigit()
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption)
    }
}
