import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. The world is a planner on
/// textured paper: ink text, a signature script for section titles, dashed rules and cards, one rose
/// accent, and watercolour category colours. Light and dark are designed together.
enum Theme {
    /// Rose. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A1720)
    /// A wash of the accent behind selected chips and cards.
    static let accentWash = accent.opacity(0.13)
    /// Money left, income and goals on track.
    static let positive = Color(light: 0x3F9E5E, dark: 0x7FCB92)
    /// Over budget and destructive actions.
    static let over = Color(light: 0xD0473C, dark: 0xF07F72)
    /// Shown under the paper texture and wherever the texture cannot be, such as the launch screen.
    static let paper = Color(light: 0xF6F3EE, dark: 0x2A2324)
    /// Cards that sit on the paper.
    static let card = Color(light: 0xFFFDFB, dark: 0x352C2E)
    static let ink = Color(light: 0x221C1E, dark: 0xF3ECEC)
    static let secondary = Color(light: 0x6F6567, dark: 0xBCB0B2)
    static let muted = Color(light: 0x9A9092, dark: 0x8C8082)
    /// Dashed rules and card outlines.
    static let rule = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.2)
    /// Unselected chips, fields and the "No" button.
    static let fill = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.06)
    /// Ticks of a progress bar that are still to fill.
    static let track = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.12)
    /// Solid hairlines between form and settings rows (lists keep the dashed rule).
    static let hairline = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.1)
    /// The glyph on a watercolour category disc: white on the deep light palette, ink on the pale dark one.
    static let onDisc = Color(light: 0xFFFFFF, dark: 0x2A2324)
    /// Highlighter strokes behind the summary captions.
    static let highlightBalance = Color(light: 0x8FB3E8, dark: 0x5B7FB8).opacity(0.45)
    static let highlightIncome = positive.opacity(0.3)
    static let highlightExpenses = accent.opacity(0.28)

    /// Watercolour category colours, indexed by `Category.colorIndex`.
    static let categoryColors: [Color] = [
        Color(light: 0xE0638F, dark: 0xF08DAE),
        Color(light: 0xE8954A, dark: 0xF2B27A),
        Color(light: 0xC9A02C, dark: 0xE9CB6E),
        Color(light: 0x4FA868, dark: 0x80C994),
        Color(light: 0x3E9FA3, dark: 0x73C3C6),
        Color(light: 0x5B86C9, dark: 0x8DACDD),
        Color(light: 0x9A6BC9, dark: 0xBA98DD),
        Color(light: 0xA9785B, dark: 0xCDA187),
    ]

    static func color(_ index: Int) -> Color {
        categoryColors[((index % categoryColors.count) + categoryColors.count) % categoryColors.count]
    }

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
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 20
        static let field: CGFloat = 12
        static let card: CGFloat = 20
        /// Onboarding answer cards.
        static let option: CGFloat = 16
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
        static let dash = StrokeStyle(lineWidth: 1, dash: [4, 4])
        static let tick: CGFloat = 2.5
        static let tickGap: CGFloat = 3
    }

    enum Size {
        static let hit: CGFloat = 44
        /// Chevrons beside a period title and icons in crowded top bars: full height, narrower.
        static let barButton: CGFloat = 36
        static let button: CGFloat = 60
        static let row: CGFloat = 56
        /// Onboarding answer cards.
        static let option: CGFloat = 60
        /// Chips and kind pills.
        static let pill: CGFloat = 38
        /// The amount typed in the transaction editor, before Dynamic Type scaling.
        static let entryAmount: CGFloat = 48
        static let disc: CGFloat = 32
        static let discLarge: CGFloat = 44
        static let fab: CGFloat = 56
        static let tickBar: CGFloat = 28
        static let tickBarSmall: CGFloat = 16
        static let donut: CGFloat = 232
        static let badge: CGFloat = 44
        static let swatch: CGFloat = 44
        static let blob: CGFloat = 132
        static let sprig: CGFloat = 180
    }

    enum Typeface {
        private static let scriptName = "MrsSaintDelafield-Regular"
        private static let serifName = "Cormorant Garamond"

        /// Section titles: Summary, Income, Expenses, weekday names.
        static let script = Font.custom(scriptName, size: 52, relativeTo: .largeTitle)
        static let scriptSmall = Font.custom(scriptName, size: 36, relativeTo: .title)
        /// The welcome screen's two lines.
        static let scriptHero = Font.custom(scriptName, size: 72, relativeTo: .largeTitle)
        /// Onboarding questions and the paywall headline.
        static let question = Font.custom(serifName, size: 34, relativeTo: .title).weight(.medium).italic()
        /// Net worth and the amount being entered.
        static let numeral = Font.custom(serifName, size: 52, relativeTo: .largeTitle).weight(.medium).italic()
        static let numeralMedium = Font.custom(serifName, size: 34, relativeTo: .title).weight(.semibold).italic()

        /// Uppercase, letter-spaced navigation titles.
        static let nav = Font.system(.callout, weight: .semibold)
        /// The day number on a day badge.
        static let dayNumber = Font.custom(serifName, size: 22, relativeTo: .title2).weight(.semibold).italic()
        static let caption = Font.system(.caption, weight: .medium)
        static let amount = Font.system(.title3, weight: .regular).monospacedDigit()
        /// Balance, income and expenses in the Summary.
        static let summary = Font.system(.title2, weight: .regular).monospacedDigit()
        static let title3 = Font.title3
        static let headline = Font.headline
        static let body = Font.body
        static let callout = Font.callout
        static let footnote = Font.footnote
        /// The full-width CONTINUE-style button: larger and lighter than the pill buttons.
        static let button = Font.system(.body, weight: .regular)
        /// Uppercase labels on outlined pill buttons and kind pills.
        static let pillLabel = Font.system(.subheadline, weight: .semibold)
    }

    /// Letter spacing for uppercase captions and pill labels.
    static let tracking: CGFloat = 1.6
    /// Wider letter spacing for navigation titles and outlined pill buttons.
    static let trackingWide: CGFloat = 2
    /// Light letter spacing for the full-width button.
    static let trackingButton: CGFloat = 1
}

extension Color {
    /// A colour that follows the light/dark appearance. Hex values as 0xRRGGBB.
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
