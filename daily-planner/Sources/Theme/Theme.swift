import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// The live accent is the app color the person picked (`AppModel.themeColor`), applied as `.tint`;
/// views read it with `.tint` so a new pick recolors everything at once.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). The default app color.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color.white
    static let background = Color(light: 0xF7F6FB, dark: 0x121320)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1D2C)
    /// Chips, fields and segmented tracks sit on this.
    static let sunk = Color(light: 0xEFEEF6, dark: 0x262739)
    static let ink = Color(light: 0x1D1E33, dark: 0xEDEDF7)
    static let secondary = Color(light: 0x5D5F7A, dark: 0xA9ABC4)
    static let muted = Color(light: 0x8E90A8, dark: 0x75779A)
    static let hairline = Color(light: 0x1D1E33, dark: 0xEDEDF7).opacity(0.08)
    static let success = Color(light: 0x2E9E6A, dark: 0x5CC492)
    static let danger = Color(light: 0xD9483B, dark: 0xF07A6E)
    static let star = Color(light: 0xE8A317, dark: 0xF2BE4A)
    /// The bedtime onboarding step: a night sky.
    static let nightTop = Color(light: 0x23285E, dark: 0x171A44)
    static let nightBottom = Color(light: 0x5B66B8, dark: 0x343C83)
    static let nightButton = Color(light: 0x3A438F, dark: 0x5562C4)
    /// The wake-up onboarding step: a sunrise.
    static let dawnPink = Color(light: 0xFCE1E3, dark: 0x3A2733)
    static let dawnTop = Color(light: 0xFFE7D4, dark: 0x3E2C2C)
    static let dawnBottom = Color(light: 0xFFF0C8, dark: 0x3B3322)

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
        /// The white sheet the day list sits on, and the paywall's bottom bar.
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        /// Minimum hit target.
        static let target: CGFloat = 44
        /// Width of the task capsule on the timeline.
        static let capsule: CGFloat = 46
        /// Timeline points per minute of task duration.
        static let pointsPerMinute: CGFloat = 1.2
        /// The time column on the timeline.
        static let timeColumn: CGFloat = 44
        /// The add button floating over the tab bar.
        static let fab: CGFloat = 56
        /// How far the "+" sits above the bottom edge, clear of the floating tab bar.
        static let fabLift: CGFloat = 72
        /// One row of the time wheel.
        static let wheelRow: CGFloat = 40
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
        /// Editor and settings section labels: "When?", "How long?". Quiet, not bold.
        static let section = Font.system(.title3, design: .rounded)
        /// The light half of a two-weight intro title: "Welcome to".
        static let displayLight = Font.system(.largeTitle, design: .rounded, weight: .light)
        static let micro = Font.system(.caption2, weight: .medium)
    }

    /// Dynamic Type cap for chrome inside fixed shapes (week strip, capsules, wheels).
    static let denseTypeLimit = DynamicTypeSize.xxxLarge
}
