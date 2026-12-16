import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Daily Dots is a soft pastel
/// board on warm cream: habit cards take one of eight pastel colors (`HabitColor`), the rose-coral
/// accent marks every primary action, and dark mode keeps the same pastels as glows on plum.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Every accent tint below derives from it.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and glyphs on the accent: white on the rose, ink on the lighter dark-mode rose.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A1418)
    static let accentTint = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark, lightOpacity: 0.12, darkOpacity: 0.18)
    static let accentSoft = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark, lightOpacity: 0.32, darkOpacity: 0.36)

    static let background = Color(light: 0xFFF8F5, dark: 0x16121A)
    /// The pink wash at the top of onboarding, the paywall and the Me header.
    static let wash = Color(light: 0xFFE4E4, dark: 0x3A2230)
    static let surface = Color(light: 0xFFFFFF, dark: 0x221C26)
    static let sunken = Color(light: 0xF7EEEB, dark: 0x1C171F)
    static let track = Color(light: 0xEFE3E0, dark: 0x352C38)
    static let ink = Color(light: 0x2B2024, dark: 0xF7EEF0)
    static let secondary = Color(light: 0x76666C, dark: 0xBBADB2)
    static let muted = Color(light: 0x9C8B92, dark: 0x8C7D83)
    static let hairline = Color(light: 0x2B2024, dark: 0xF7EEF0, lightOpacity: 0.08, darkOpacity: 0.12)
    static let streak = Color(light: 0xE8873A, dark: 0xF5A35E)
    static let success = Color(light: 0x2F9E62, dark: 0x6FD69B)
    static let gold = Color(light: 0xD69A1E, dark: 0xF2C14E)
    static let danger = Color(light: 0xC2412D, dark: 0xFF7A66)
    static let scrim = Color.black.opacity(0.4)
    static let shadow = Color(light: 0x6B3A44, dark: 0x000000, lightOpacity: 0.10, darkOpacity: 0.4)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let section: CGFloat = 40
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 16
    }

    enum Radius {
        static let card: CGFloat = 20
        static let control: CGFloat = 16
        static let small: CGFloat = 12
        static let chip: CGFloat = 8
        /// Panels rising from the bottom edge, like the welcome's title panel.
        static let sheet: CGFloat = 32
        /// The phone outline on onboarding feature steps.
        static let phone: CGFloat = 36
        /// Home habit cards and preset rows: a little tighter than content cards.
        static let row: CGFloat = 16
    }

    enum Size {
        static let tapTarget: CGFloat = 44
        static let primaryButton: CGFloat = 56
        /// Habit icon inside a card, a list row and the picker.
        static let habitIcon: CGFloat = 36
        static let habitIconLarge: CGFloat = 56
        static let cardButton: CGFloat = 40
        static let cardMinHeight: CGFloat = 64
        /// The white + or check at the end of a Home card.
        static let cardTrailing: CGFloat = 30
        /// How far the + sits below centre, so the streak badge above it never touches it.
        static let cardTrailingDrop: CGFloat = 7
        /// The day circles in the Home week strip.
        static let dayCircle: CGFloat = 32
        /// The ring around each Home week-strip day and its progress arc.
        static let dayRing: CGFloat = 2.5
        static let moodButton: CGFloat = 60
        static let moodFace: CGFloat = 44
        static let moodFaceLarge: CGFloat = 96
        static let moodFaceSmall: CGFloat = 28
        static let gauge: CGFloat = 260
        static let gaugeStroke: CGFloat = 20
        static let ringStroke: CGFloat = 10
        static let flame: CGFloat = 18
        static let calendarCell: CGFloat = 36
        static let yearCell: CGFloat = 10
        static let yearGap: CGFloat = 2
        static let weekGridCell: CGFloat = 24
        static let illustration: CGFloat = 220
        static let illustrationSmall: CGFloat = 160
        /// The yes-step characters, which fill the middle of the screen.
        static let illustrationLarge: CGFloat = 300
        static let avatar: CGFloat = 64
        static let swatch: CGFloat = 32
        static let tabIcon: CGFloat = 22
        static let tabBar: CGFloat = 64
        static let progressBar: CGFloat = 8
        static let onboardingBar: CGFloat = 4
        static let checkBadge: CGFloat = 24
        static let planCardWidth: CGFloat = 168
        static let planCardHeight: CGFloat = 176
        static let graphHeight: CGFloat = 320
        /// The milestone rings on the onboarding habit curve.
        static let graphDot: CGFloat = 16
        static let chartHeight: CGFloat = 140
        static let donut: CGFloat = 132
        static let laurel: CGFloat = 28
        /// Keeps the three welcome laurels the same width apart.
        static let laurelText: CGFloat = 170
        /// The Add keypad sheet on the habit page.
        static let keypadSheet: CGFloat = 400
        static let keypadDisplay: CGFloat = 76
        static let keypadKey: CGFloat = 52
        static let keypadSide: CGFloat = 80
        /// The solid Add pill on the habit page.
        static let addPill: CGFloat = 132
        /// The round category icons on New Habit.
        static let categoryIcon: CGFloat = 48
        /// The square the mood faces ring around in the mood picker.
        static let moodRing: CGFloat = 320
        /// Space above the mood ring, so it sits in the upper middle as in the reference.
        static let moodRingTop: CGFloat = 96
        /// The phone outline around onboarding feature mockups.
        static let phoneMock: CGFloat = 280
        static let phoneIsland: CGFloat = 72
        /// The day rings in the onboarding Home mockup.
        static let mockDay: CGFloat = 24
        static let mockRing: CGFloat = 56
    }

    enum Opacity {
        static let pressed: Double = 0.7
        static let disabled: Double = 0.4
        static let ghost: Double = 0.45
    }

    enum Line {
        static let hairline: CGFloat = 1
        static let selection: CGFloat = 2
        static let dash: [CGFloat] = [3, 3]
    }

    enum Typeface {
        private static let bold = "BricolageGrotesque-Bold"
        private static let semibold = "BricolageGrotesque-SemiBold"

        /// The big value on the habit page gauge and the Report numbers.
        static let numeral = Font.custom(bold, size: 48, relativeTo: .largeTitle)
        static let numeralSmall = Font.custom(bold, size: 28, relativeTo: .title2)
        /// Digits on the Add keypad.
        static let keypad = Font.system(.title2, design: .rounded, weight: .medium)
        /// Onboarding, paywall and empty-state titles.
        static let title = Font.custom(bold, size: 28, relativeTo: .title)
        /// Screen titles in the navigation row ("Today", "Group").
        static let screenTitle = Font.custom(semibold, size: 20, relativeTo: .title3)
        /// Card headings.
        static let heading = Font.custom(semibold, size: 18, relativeTo: .headline)
        static let body = Font.system(.body, design: .rounded)
        static let bodyStrong = Font.system(.body, design: .rounded, weight: .semibold)
        /// Habit names on Home cards and preset rows.
        static let bodyMedium = Font.system(.body, design: .rounded, weight: .medium)
        static let label = Font.system(.subheadline, design: .rounded, weight: .semibold)
        static let callout = Font.system(.subheadline, design: .rounded)
        static let button = Font.system(.headline, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)
        static let captionStrong = Font.system(.footnote, design: .rounded, weight: .semibold)
        static let micro = Font.system(.caption2, design: .rounded, weight: .semibold)
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB, with an optional
    /// opacity per appearance.
    init(light: UInt32, dark: UInt32, lightOpacity: Double = 1, darkOpacity: Double = 1) {
        self.init(uiColor: UIColor { @Sendable traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(rgb: dark, alpha: darkOpacity)
                : UIColor(rgb: light, alpha: lightOpacity)
        })
    }
}

private extension UIColor {
    nonisolated convenience init(rgb: UInt32, alpha: Double) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: alpha
        )
    }
}
