import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
nonisolated enum Theme {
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
    /// The label on the plan that saves money. White text stays readable on it by day and night.
    static let savings = Color(light: 0x147A54, dark: 0x147A54)
    static let danger = Color(light: 0xD64545, dark: 0xF07272)
    /// The blank paper of index cards and the cut edge you see when one turns.
    static let paper = Color(light: 0xFFFFFF, dark: 0xECE9F4)
    static let paperEdge = Color(light: 0xD9D5E6, dark: 0xA6A1B8)
    /// The band of the tear-off calendar, and days with study.
    static let flame = Color(light: 0xF0663C, dark: 0xE8744D)
    /// Today's card on Home.
    static let today = Color(light: 0x5B3DE0, dark: 0x3A2A8C)
    /// The page behind the streak calendar.
    static let streak = Color(light: 0x4A2FC7, dark: 0x1B1440)
    /// The line under the question on an index card.
    static let ruled = Color(light: 0xF2A79B, dark: 0x8C4F49)
    /// The panel on the back of Recallo's own cards.
    static let cardBack = Color(light: 0x6C4CF1, dark: 0x4B34B0)
    /// Ink on paper and on white buttons, the same by day and night.
    static let onPaper = Color(light: 0x17161F, dark: 0x17161F)
    /// The boards the boxes stand on.
    static let board = Color(light: 0xDAD6E8, dark: 0x2B2937)
    static let boardTop = Color(light: 0xEBE8F4, dark: 0x3A3749)
    /// Toasts: dark in light mode, light in dark mode.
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
        /// A deck's box.
        static let box: CGFloat = 12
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
        /// Height of the floating tab bar.
        static let tabBar: CGFloat = 60
    }

    /// Headlines and numbers are set like the print on a box: heavy and condensed. Text is the system font.
    enum Typeface {
        /// Page titles and questions.
        static let display = Font.system(.title, weight: .heavy).width(.condensed)
        /// Section and card titles.
        static let title = Font.system(.title2, weight: .heavy).width(.condensed)
        /// Big claims, where the words are the point.
        static let statement = Font.system(size: 40, weight: .heavy).width(.condensed)
        /// The one big number on a page.
        static let number = Font.system(size: 64, weight: .black).width(.condensed)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption2, weight: .semibold)
        /// Print on a box front, sized to the box.
        static func cover(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy).width(.condensed) }
    }
}

nonisolated extension Color {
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
