import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Light is designed first, as in
/// the reference: a blush-white page, white cards, one rose pink for actions, periods and selection,
/// a soft violet for secondary actions, and a deep indigo for the big countdown. Dark keeps the roles
/// on a plum-black page.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Primary buttons, period days, selection.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A0D16)
    /// A pale wash of the accent behind selected rows, chips and secondary pink buttons.
    static let accentSoft = Color(light: 0xFDE6EC, dark: 0x3B1E2A)
    /// Secondary actions ("Add symptom", "Add note") and the selected day in the calendar.
    static let violet = Color(light: 0x6F5CC4, dark: 0xA797F2)
    static let violetSoft = Color(light: 0xEEEAFB, dark: 0x2A2445)
    static let onViolet = Color(light: 0xFFFFFF, dark: 0x16112E)
    /// The countdown and hero headlines on Today.
    static let indigo = Color(light: 0x2E2366, dark: 0xEDE8FF)
    static let star = Color(light: 0xE0A21B, dark: 0xF2C14E)
    static let success = Color(light: 0x2E8B65, dark: 0x5CC79A)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    static let background = Color(light: 0xFFF7F8, dark: 0x140F16)
    static let surface = Color(light: 0xFFFFFF, dark: 0x221A25)
    /// Fields, wells and unselected option rows.
    static let well = Color(light: 0xF7EEF1, dark: 0x2D2330)
    static let ink = Color(light: 0x22161C, dark: 0xF5ECEF)
    static let muted = Color(light: 0x6E5F67, dark: 0xA898A1)
    static let track = Color(light: 0xF0E3E8, dark: 0x352A37)
    static let hairline = Color(light: 0xEADDE2, dark: 0x3A2E3C)

    /// Cycle phases, as in the reference's phase legend: period red-pink, follicular grey,
    /// fertile orange, luteal teal. Ovulation is the deepest orange.
    enum Phase {
        static let period = Theme.accent
        static let follicular = Color(light: 0xB3A6AD, dark: 0x7A6C77)
        static let fertile = Color(light: 0xF2A65A, dark: 0xF5B676)
        static let fertileSoft = Color(light: 0xFDEEDD, dark: 0x3A2A1C)
        static let ovulation = Color(light: 0xE0762A, dark: 0xF39A4E)
        static let luteal = Color(light: 0x3FA79C, dark: 0x5CC2B6)
    }

    nonisolated enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let small: CGFloat = 12
        static let row: CGFloat = 16
        static let card: CGFloat = 24
        /// The bottom corners of the tinted band on the yes/no questions.
        static let band: CGFloat = 40
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 8
        static let bigRing: CGFloat = 12
        static let chart: CGFloat = 3
    }

    /// The largest text size for chrome drawn inside a fixed shape (calendar cells, rings, the tab
    /// bar plus, the onboarding preview phones). Everything else grows with the user's setting.
    static let denseTypeLimit = DynamicTypeSize.accessibility1
    /// The largest text size inside drawn illustrations (theme previews, mock notification).
    static let illustrationTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 58
        static let softButton: CGFloat = 48
        static let pillToggle: CGFloat = 34
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 58
        static let goalCard: CGFloat = 100
        static let goalArt: CGFloat = 84
        static let roundAnswer: CGFloat = 112
        /// One row of the onboarding number wheels, and its numeral.
        static let wheelRow: CGFloat = 64
        static let wheelNumber: CGFloat = 40
        /// The illustrated scenes on the yes/no questions.
        static let sceneArt: CGFloat = 260
        /// How far a step's tinted band reaches up past its own top, behind the header and the
        /// status bar, so the colour runs to the top of the screen.
        static let backdropReach: CGFloat = 400
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 6
        /// The loader's bar, tall enough to carry its percentage inside the fill.
        static let percentBar: CGFloat = 28
        static let percentBarMinFill: CGFloat = 56
        static let heroArt: CGFloat = 220
        static let stepArt: CGFloat = 180
        static let buddy: CGFloat = 104
        static let smallArt: CGFloat = 72
        static let cardArt: CGFloat = 64
        static let cardFeatureArt: CGFloat = 112
        static let carouselCard: CGFloat = 132
        static let articleCard: CGFloat = 156
        static let routineCard: CGFloat = 220
        static let cardRing: CGFloat = 64
        static let sheetRing: CGFloat = 132
        static let dayCell: CGFloat = 40
        /// A day on the period-date pickers: label, date and check circle.
        static let periodCell: CGFloat = 72
        static let periodCheck: CGFloat = 26
        /// The short pink mark under each month's name on the period-date pickers.
        static let monthMark: CGFloat = 28
        static let miniCell: CGFloat = 14
        static let themePreview: CGFloat = 200
        static let chart: CGFloat = 180
        static let plusButton: CGFloat = 56
        static let heroNumber: CGFloat = 52
        static let star: CGFloat = 28
    }

    enum Typeface {
        /// Serif headlines, as the reference sets "Welcome" and the countdown.
        static let display = Font.system(.largeTitle, design: .serif, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .bold)
        /// The question at the top of every onboarding step.
        static let stepTitle = Font.system(.title, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let callout = Font.system(.callout, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)
        static let small = Font.system(.caption, design: .rounded)
        static let badge = Font.system(.caption2, design: .rounded).weight(.bold)

        /// The countdown number on Today. The size comes from a `@ScaledMetric` in the view.
        static func hero(_ size: CGFloat) -> Font {
            .system(size: size, weight: .bold, design: .serif)
        }

        /// The numerals on the onboarding wheels. The size comes from a `@ScaledMetric` in the view.
        static func wheel(_ size: CGFloat) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
    }

    /// Press feedback: every tappable card and button dims and settles a little, no movement.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
