import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Daily Dots is a small print shop:
/// warm newsprint, sheets of lighter paper, a dark outline ink and eight bright inks (`HabitColor`).
/// In the dark the paper turns deep blue and the outline turns to paper.
enum Theme {
    /// Dot's own ink and every primary action. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and glyphs on the accent.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1B1428)

    static let background = Color(light: 0xF1EADB, dark: 0x13121D)
    /// A sheet of paper: tiles, prints and every group of rows.
    static let paper = Color(light: 0xFCF9F0, dark: 0x211F31)
    /// Something pressed into the paper: fields, unselected keys.
    static let sunken = Color(light: 0xEEE6D4, dark: 0x2D2A42)
    static let ink = Color(light: 0x20223F, dark: 0xF6EFE0)
    static let secondary = Color(light: 0x5F5B6B, dark: 0xB9B3C6)
    /// The dark outline of every print; on a dark sheet it turns to paper.
    static let line = Color(light: 0x20223F, dark: 0xFAF0DE)
    /// The pencil marks of a picture that is still to be printed.
    static let ghost = Color(light: 0xC6B99D, dark: 0x625D80)
    static let hairline = Color(light: 0x20223F, dark: 0xF6EFE0, lightOpacity: 0.10, darkOpacity: 0.14)
    static let success = Color(light: 0x007A4D, dark: 0x54D39A)
    static let danger = Color(light: 0xB72C1E, dark: 0xFF8A78)
    static let shadow = Color(light: 0x4A3B1E, dark: 0x000000, lightOpacity: 0.14, darkOpacity: 0.45)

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
        /// Sheets of paper have almost square corners; groups of rows are softer.
        static let sheet: CGFloat = 8
        static let card: CGFloat = 18
        static let control: CGFloat = 14
    }

    enum Size {
        static let tapTarget: CGFloat = 44
        static let primaryButton: CGFloat = 56
        /// Two-ink icons: in a row, in a chip and in a picker.
        static let icon: CGFloat = 34
        static let iconLarge: CGFloat = 52
        /// The round button on a tile.
        static let tileButton: CGFloat = 46
        /// The unprinted edge round a picture.
        static let margin: CGFloat = 8
        /// The dot of a day in the week row and in a month.
        static let day: CGFloat = 34
        /// The big sheet on a habit's page never grows past this.
        static let bigSheet: CGFloat = 340
        static let tabBar: CGFloat = 64
        static let tabDot: CGFloat = 36
        /// Empty room under the last row, so the tab bar never covers it.
        static let barRoom: CGFloat = 104
        static let face: CGFloat = 40
        static let faceLarge: CGFloat = 92
        static let chart: CGFloat = 150
        static let swatch: CGFloat = 34
        static let keypadKey: CGFloat = 54
    }

    enum Opacity {
        static let disabled: Double = 0.4
        static let skipped: Double = 0.45
    }

    enum Line {
        static let hairline: CGFloat = 1
        static let selection: CGFloat = 2.5
    }

    enum Typeface {
        private static let bold = "BricolageGrotesque-Bold"
        private static let semibold = "BricolageGrotesque-SemiBold"

        /// The day's name on Today, the value on a habit's page.
        static let poster = Font.custom(bold, size: 38, relativeTo: .largeTitle)
        /// Page titles and questions.
        static let title = Font.custom(bold, size: 29, relativeTo: .title)
        static let numeral = Font.custom(bold, size: 26, relativeTo: .title2)
        static let heading = Font.custom(semibold, size: 19, relativeTo: .headline)
        /// Habit names on tiles and rows.
        static let name = Font.custom(semibold, size: 17, relativeTo: .headline)
        static let button = Font.custom(semibold, size: 18, relativeTo: .headline)
        static let keypad = Font.custom(semibold, size: 24, relativeTo: .title2)
        static let body = Font.body
        static let bodyStrong = Font.body.weight(.semibold)
        static let callout = Font.subheadline
        static let label = Font.subheadline.weight(.semibold)
        static let caption = Font.footnote
        static let captionStrong = Font.footnote.weight(.semibold)
        static let micro = Font.caption2.weight(.semibold)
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
