import SwiftUI

/// The only place colors, spacing, rules, radii and type are defined. The app is printed like a
/// Nutrition Facts label: ink on paper, heavy rules, no shadows. Light and dark are designed together.
enum Theme {
    /// The calorie ring and today. Used rarely; the chrome stays ink.
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The accent when it is small text on paper: the same hue, stepped until it keeps 4.5:1.
    static let accentInk = Color(
        light: ReadableColor.adjusted(AppConfig.accentLight, on: paperLight),
        dark: ReadableColor.adjusted(AppConfig.accentDark, on: paperDark)
    )
    static let paper = Color(light: paperLight, dark: paperDark)
    static let ink = Color(light: 0x0E0E0E, dark: 0xF2F2EE)
    /// Text on the ink button.
    static let onInk = Color(light: 0xFAFAF8, dark: 0x0A0A0A)
    static let secondary = Color(light: 0x6B6B66, dark: 0xA3A39C)
    static let muted = Color(light: 0x8A8A84, dark: 0x7A7A74)
    /// 1 pt rules between rows.
    static let hairline = Color(light: 0xD4D4CE, dark: 0x333331)
    /// Empty ring and bar tracks.
    static let track = Color(light: 0xE9E9E4, dark: 0x232321)
    /// Over the daily target. Always paired with the words "over".
    static let over = Color(light: 0xB3261E, dark: 0xF2766B)

    static let protein = Color(light: 0x2F6FD6, dark: 0x6A9BEA)
    static let carbs = Color(light: 0xC98E14, dark: 0xE0AE45)
    static let fat = Color(light: 0x2E9A63, dark: 0x4FBF85)

    private static let paperLight: UInt32 = 0xFAFAF8
    private static let paperDark: UInt32 = 0x0A0A0A

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    /// Rule weights, as on a printed label.
    enum Rule {
        /// Under a label title and at the foot of a label.
        static let heavy: CGFloat = 8
        /// Between groups inside a label.
        static let medium: CGFloat = 3
        /// Between rows.
        static let hair: CGFloat = 1
        /// The outline of the meal picker.
        static let box: CGFloat = 1.5
        /// The frame around the Nutrition Facts panel, like the box on a printed label.
        static let frame: CGFloat = 2
        /// The outline of an empty slot that adds something.
        static let dashed = StrokeStyle(lineWidth: hair, dash: [3, 3])
    }

    enum Opacity {
        static let disabled = 0.3
        /// Days of the week still to come.
        static let future = 0.35
        /// The empty part of a macro ring, in the macro's own color.
        static let macroTrack = 0.18
    }

    /// The two-week bar chart.
    enum Chart {
        /// Bar width as a share of its day slot.
        static let barRatio = 0.56
        /// Headroom above the target line.
        static let headroom = 1.2
        /// A day with nothing logged gets a stub this share of the axis tall.
        static let stub = 0.012
        /// The dashed target line.
        static let targetLine = StrokeStyle(lineWidth: Rule.hair, dash: [3, 4])
    }

    enum Radius {
        /// Buttons and fields. Everything else is square, like print.
        static let control: CGFloat = 6
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The links row under the primary button (Restore, Terms, Privacy; empty on onboarding).
        static let linksRow: CGFloat = 44
        static let tapTarget: CGFloat = 44
        /// The Today ring. 272 fits a 320 pt Display Zoom screen inside the gutters.
        static let heroRing: CGFloat = 272
        static let dayRing: CGFloat = 220
        static let welcomeRing: CGFloat = 232
        static let paywallRing: CGFloat = 132
        static let weekRing: CGFloat = 36
        static let weekRingStroke: CGFloat = 3.5
        static let colorKey: CGFloat = 10
        static let chartHeight: CGFloat = 190
        static let progressBar: CGFloat = 4
        /// The accent bar under today in the week strip.
        static let todayBar: CGFloat = 2
        static let outlineButton: CGFloat = 48
        static let stepperValue: CGFloat = 52
        /// The value column of the plan label.
        static let valueColumn: CGFloat = 72
        /// The fill bar under each row of the Nutrition Facts panel.
        static let panelBar: CGFloat = 4
        /// The protein, carbs and fat split under a logged food.
        static let splitBar: CGFloat = 3
        /// The split bar's width: short, so it reads as a key, not a progress bar.
        static let splitBarWidth: CGFloat = 96
        /// The plus square on an empty meal row.
        static let addSquare: CGFloat = 28
    }

    enum Typeface {
        /// Screen titles and label headings: black, like "Nutrition Facts".
        static let display = Font.system(.largeTitle, weight: .black)
        static let title = Font.system(.title, weight: .heavy)
        /// Meal names and group headings.
        static let section = Font.system(.title3, weight: .heavy)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        /// Big figures: totals, stats, the target.
        static let figure = Font.system(.title2, weight: .black)
        static let figureLarge = Font.system(.largeTitle, weight: .black)
        /// Gram values and small numbers, as in the label's gram column.
        static let grams = Font.system(.subheadline, design: .monospaced)
        static let gramsSmall = Font.system(.footnote, design: .monospaced)
        /// Tight tracking for the big black numeral inside a ring (display size only).
        static let numeralTracking: CGFloat = -1

        /// The number in the middle of a ring. Sized from the ring, not Dynamic Type: the ring is a
        /// fixed drawing and the number scales down to fit it.
        static func ringNumeral(size: CGFloat) -> Font {
            .system(size: size, weight: .black).width(.compressed)
        }

        /// The screen title on Today, History and a day: compressed black, like "Nutrition Facts"
        /// across the top of a label. The size comes from a `@ScaledMetric` at the call site.
        static func masthead(size: CGFloat) -> Font {
            .system(size: size, weight: .black).width(.compressed)
        }
        /// Base size for the masthead before Dynamic Type scaling.
        static let mastheadSize: CGFloat = 52
        /// The figures in the History stat box: compressed black, like the label's big numbers.
        static let statFigure = Font.system(.title, weight: .black).width(.compressed)
        /// "Nutrition Facts" on the panel.
        static let panelTitle = Font.system(.title, weight: .black).width(.compressed)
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
