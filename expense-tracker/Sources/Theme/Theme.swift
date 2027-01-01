import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. The world is a desk with paper
/// envelopes on it: ink text, italic book letters for titles and names, one rose accent, and
/// watercolour paper in eight category colours. Light and dark are designed together.
enum Theme {
    /// Rose. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A1720)
    /// The accent for words: a little deeper, so small text stays readable on paper.
    static let accentInk = accent.mix(with: ink, by: 0.22)
    /// A wash of the accent behind selected chips and cards.
    static let accentWash = accent.opacity(0.13)
    /// Money left, income and goals on track.
    static let positive = Color(light: 0x2F7F4A, dark: 0x7FCB92)
    /// Over budget and destructive actions.
    static let over = Color(light: 0xC23D33, dark: 0xF07F72)
    /// Shown under the paper texture and wherever the texture cannot be, such as the launch screen.
    static let paper = Color(light: 0xF6F3EE, dark: 0x2A2324)
    /// Cards that sit on the paper.
    static let card = Color(light: 0xFFFDFB, dark: 0x352C2E)
    /// The chosen part of a switch: paper that lies a little higher than a card.
    static let picked = Color(light: 0xFFFDFB, dark: 0x564A4D)
    static let ink = Color(light: 0x221C1E, dark: 0xF3ECEC)
    static let secondary = Color(light: 0x675D5F, dark: 0xBCB0B2)
    /// Small marks such as chevrons. Words use `secondary`.
    static let muted = Color(light: 0x8C8183, dark: 0x9A8E90)
    /// The thin line between rows of one card.
    static let rule = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.1)
    /// Unselected chips and fields.
    static let fill = Color(light: 0x221C1E, dark: 0xF3ECEC).opacity(0.06)
    /// The glyph on a category disc: white on the deep light palette, ink on the pale dark one.
    static let onDisc = Color(light: 0xFFFFFF, dark: 0x2A2324)
    /// Banknotes: green paper and the ink printed on it.
    static let note = Color(light: 0xDCE7D2, dark: 0xA9BBA0)
    static let noteInk = Color(light: 0x5C7F5E, dark: 0x3E5740)
    /// Sealing wax, and the mark pressed into it.
    static let wax = Color(light: 0xB23A48, dark: 0xA83F4C)
    static let onWax = Color(light: 0xF6D9D6, dark: 0xF2CFCC)
    /// The soft shadow that one piece of paper throws on the next.
    static let shadow = Color(light: 0x5A3A42, dark: 0x000000).opacity(0.2)

    /// Envelope paper in a category colour, and its inside.
    static func envelope(_ tint: Color) -> Color { card.mix(with: tint, by: 0.2) }
    static func envelopeInside(_ tint: Color) -> Color { card.mix(with: tint, by: 0.42) }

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

    /// What VoiceOver calls them.
    static let colorNames = ["Rose", "Orange", "Yellow", "Green", "Teal", "Blue", "Purple", "Brown"]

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
        static let field: CGFloat = 12
        static let card: CGFloat = 20
    }

    enum Stroke {
        static let selected: CGFloat = 1.5
        static let tick: CGFloat = 2.5
        static let tickGap: CGFloat = 3
    }

    enum Size {
        static let hit: CGFloat = 44
        static let button: CGFloat = 56
        static let row: CGFloat = 56
        static let pill: CGFloat = 38
        static let disc: CGFloat = 34
        static let tickBar: CGFloat = 22
        static let badge: CGFloat = 42
        static let tabBar: CGFloat = 60
        /// Free space under the last row of a tab, so it can be scrolled clear of the bar.
        static let tabClearance: CGFloat = 104
        /// The amount typed in the entry editor, before Dynamic Type scaling.
        static let entryAmount: CGFloat = 54
    }

    enum Typeface {
        private static let scriptName = "MrsSaintDelafield-Regular"
        private static let serifName = "Cormorant Garamond"

        private static func serif(_ size: CGFloat, _ style: Font.TextStyle, _ weight: Font.Weight = .semibold) -> Font {
            Font.custom(serifName, size: size, relativeTo: style).weight(weight).italic()
        }

        /// Handwriting, for the two times the app writes something itself: its name and a new month.
        static let script = Font.custom(scriptName, size: 76, relativeTo: .largeTitle)
        /// What is left to spend, and net worth.
        static let hero = serif(60, .largeTitle)
        /// The title of a page and of a tab.
        static let title = serif(34, .largeTitle)
        /// The title of a card or a group.
        static let heading = serif(25, .title2)
        /// The name on an envelope.
        static let name = serif(21, .title3)
        static let dayNumber = serif(21, .title3)

        static let body = Font.body
        static let callout = Font.callout
        static let amount = Font.body.monospacedDigit()
        static let footnote = Font.footnote
        static let button = Font.system(.body, weight: .semibold)
        static let label = Font.system(.callout, weight: .semibold)
        static let micro = Font.system(.caption2, weight: .medium)
    }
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
