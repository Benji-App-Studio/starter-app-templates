import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. The world is a paper ledger:
/// ink on paper, hairline rules, one ledger green used rarely. Light and dark are designed together.
enum Theme {
    /// Ledger green. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x0C1714)
    /// Over budget and destructive actions.
    static let over = Color(light: 0xB8452E, dark: 0xE38A73)
    static let paper = Color(light: 0xF4F2EC, dark: 0x101614)
    /// The one raised object: the keypad sheet.
    static let raised = Color(light: 0xFBFAF7, dark: 0x18201D)
    static let ink = Color(light: 0x14211D, dark: 0xE7ECE8)
    static let secondary = Color(light: 0x5E6A64, dark: 0x9BA7A1)
    /// Quiet text that never carries meaning on its own (axis ticks, leaders).
    static let muted = Color(light: 0x89928D, dark: 0x6C7872)
    /// Ledger rules between rows.
    static let rule = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.12)
    /// The empty part of a column, meter or arc.
    static let track = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.07)
    /// The days still to come on the runway: fainter than a track.
    static let trackFaint = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.035)
    /// A pressed key or row.
    static let pressed = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.06)
    /// The runway's dotted daily-plan line.
    static let planLine = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.5)
    /// Outlines of the small drawn objects in empty states (the receipt, the waiting bars).
    static let sketch = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.3)
    /// Ruled lines drawn inside those objects.
    static let sketchFaint = Color(light: 0x14211D, dark: 0xE7ECE8).opacity(0.18)

    /// One muted tint per category, indexed by `SpendingCategory.tint`. Used only where categories
    /// must be told apart: the budget ring, its rows and the report breakdown.
    static let categoryTints: [Color] = [
        Color(light: 0xC98E4F, dark: 0xE0AE7B),
        Color(light: 0x6F9E6F, dark: 0x9BC19B),
        Color(light: 0x5F8DB3, dark: 0x8DB5D4),
        Color(light: 0xB56F8E, dark: 0xD39BB4),
        Color(light: 0x6F74A8, dark: 0x9BA0CC),
        Color(light: 0x9C8843, dark: 0xC2AF6E),
        Color(light: 0x4F9C95, dark: 0x7FC3BC),
        Color(light: 0x8E8B80, dark: 0xB5B2A8),
    ]

    static func tint(for category: SpendingCategory) -> Color {
        categoryTints[category.tint % categoryTints.count]
    }

    /// The unspent part of a category's arc on the budget ring.
    static func faintTint(for category: SpendingCategory) -> Color {
        tint(for: category).opacity(0.28)
    }

    enum Spacing {
        static let hairline: CGFloat = 2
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
        /// Runway columns and chart bars: drawn like ruled cells, barely rounded.
        static let cell: CGFloat = 2
    }

    enum Stroke {
        static let rule: CGFloat = 1
        static let today: CGFloat = 1.5
        static let ring: CGFloat = 14
        static let meter: CGFloat = 3
        /// Outlines in the drawn empty-state objects.
        static let sketch: CGFloat = 1.25
        /// The written lines on the drawn receipt.
        static let sketchLine: CGFloat = 3
        /// An outlined bar or cell that is waiting for data.
        static let outline: CGFloat = 1.5
        /// Dotted leaders, the runway's daily plan and the report's budget line.
        static let dotted = StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [0.1, 5])
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        static let hit: CGFloat = 44
        static let row: CGFloat = 52
        static let key: CGFloat = 60
        /// The leading column in rows: symbols and category dots line up here.
        static let leadingColumn: CGFloat = 24
        static let dot: CGFloat = 8
        static let runway: CGFloat = 112
        static let ring: CGFloat = 248
        static let chart: CGFloat = 180
        static let illustration: CGFloat = 88
        static let progressRule: CGFloat = 2
        /// Gap between two days on the runway.
        static let runwayGap: CGFloat = 3
        /// Width of the start, Today and end labels under the runway.
        static let runwayLabel: CGFloat = 72
        /// Gap between two arcs on the budget ring, measured along the ring.
        static let ringGap: CGFloat = 4
        /// The shortest a report bar with any spending draws, so it still reads as a bar.
        static let minBar: CGFloat = 4
        /// The ledger-green dot on the drawn receipt.
        static let sketchDot: CGFloat = 12
    }

    enum Typeface {
        private static let serif = "DMSerifDisplay-Regular"

        /// The "left today" number.
        static let numeral = Font.custom(serif, size: 88, relativeTo: .largeTitle)
        /// The amount being typed on a keypad sheet.
        static let numeralSheet = Font.custom(serif, size: 64, relativeTo: .largeTitle)
        /// Hero numbers inside onboarding and the paywall.
        static let numeralCompact = Font.custom(serif, size: 56, relativeTo: .largeTitle)
        /// Onboarding and paywall headlines, the ring centre, the report month.
        static let display = Font.custom(serif, size: 40, relativeTo: .largeTitle)
        /// Screen titles.
        static let title = Font.custom(serif, size: 34, relativeTo: .title)
        /// Question titles in onboarding.
        static let question = Font.custom(serif, size: 30, relativeTo: .title)
        /// Amounts in the right-hand column of a row.
        static let money = Font.custom(serif, size: 20, relativeTo: .body)

        static let headline = Font.headline
        static let body = Font.body
        static let callout = Font.callout
        static let caption = Font.footnote
        static let key = Font.system(.title2, design: .default, weight: .regular)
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
