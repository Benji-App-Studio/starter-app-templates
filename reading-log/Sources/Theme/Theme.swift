import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. The world is a reading
/// nook: warm paper, white cards, ink brown text, one accent family that follows the look picked
/// in Appearance, gold for streaks and leaves, forest green for goals met.
nonisolated enum Theme {
    /// Buttons, selection, rings, charts. Follows `Palette`; the default comes from `App.xcconfig`.
    static let accent = ThemeColor(.accent)
    static let onAccent = ThemeColor(.onAccent)
    static let accentSoft = ThemeColor(.accentSoft)
    static let clear = ThemeColor(.clear)

    /// Streaks, the one-time offer, stars and the "best value" badge. Ink on gold reads at 9:1.
    static let gold = ThemeColor(light: 0xE3A02C, dark: 0xF0B755)
    static let goldSoft = ThemeColor(light: 0xFCEFD2, dark: 0x3B2F17)
    static let onGold = ThemeColor(light: 0x2A1C05, dark: 0x2A1C05)
    /// A goal met, a finished book, leaves (the in-app currency). Never decoration.
    static let forest = ThemeColor(light: 0x2F6E52, dark: 0x7CC6A0)
    static let forestSoft = ThemeColor(light: 0xDFEEE5, dark: 0x1D3327)
    static let danger = ThemeColor(light: 0xB3372F, dark: 0xE5736D)
    static let onDanger = ThemeColor(light: 0xFFFFFF, dark: 0x2A0E0C)
    static let dangerSoft = ThemeColor(light: 0xF8E1DE, dark: 0x3B1F1D)
    static let star = ThemeColor(light: 0xD99A0B, dark: 0xF5C04A)

    static let background = ThemeColor(light: 0xFAF5EC, dark: 0x16120E)
    static let surface = ThemeColor(light: 0xFFFFFF, dark: 0x231D17)
    /// Fields and the inside of cards.
    static let well = ThemeColor(light: 0xF2EBDD, dark: 0x2E261E)
    static let ink = ThemeColor(light: 0x2B2118, dark: 0xF3EADC)
    static let muted = ThemeColor(light: 0x6F6254, dark: 0xB4A796)
    static let track = ThemeColor(light: 0xE9E0CF, dark: 0x3A3027)
    static let hairline = ThemeColor(light: 0xE4DAC8, dark: 0x3A3128)
    /// The dark card on the plan page and the timer page. White text sits on it in both modes.
    static let night = ThemeColor(light: 0x2B2118, dark: 0x0E0B08)
    static let onNight = ThemeColor(light: 0xF8F1E4, dark: 0xF3EADC)
    static let onNightMuted = ThemeColor(light: 0xCDBFAB, dark: 0xB4A796)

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
        static let small: CGFloat = 8
        static let control: CGFloat = 14
        static let row: CGFloat = 16
        static let card: CGFloat = 24
        static let cover: CGFloat = 10
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 16
        static let smallRing: CGFloat = 8
        static let chart: CGFloat = 3
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 58
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 6
        static let heroArt: CGFloat = 240
        static let stepArt: CGFloat = 180
        static let smallArt: CGFloat = 112
        static let avatar: CGFloat = 64
        static let tinyAvatar: CGFloat = 44
        static let stepperBox: CGFloat = 88
        static let dayDot: CGFloat = 40
        static let ring: CGFloat = 220
        static let smallRing: CGFloat = 72
        static let chart: CGFloat = 180
        static let heroCoverWidth: CGFloat = 200
        static let gridCoverWidth: CGFloat = 104
        static let rowCoverWidth: CGFloat = 52
        static let thumbCoverWidth: CGFloat = 36
        static let badge: CGFloat = 72
        static let swatch: CGFloat = 56
        static let calendarCell: CGFloat = 44
        static let planCard: CGFloat = 132
        /// The round plate a paywall feature picture sits on.
        static let featurePlate: CGFloat = 200
        static let featureArt: CGFloat = 150
        /// Plate, name and up to three lines of text.
        static let featureSlide: CGFloat = 330
        static let listArt: CGFloat = 72
        static let cardArt: CGFloat = 60
        static let badgeArt: CGFloat = 140
        /// Width of a wide scene, such as the welcome island.
        static let sceneWidth: CGFloat = 320
    }

    /// Covers keep the proportion of a paperback.
    static let coverRatio: CGFloat = 2.0 / 3.0

    /// The largest text size anywhere in the app. Text follows the reader's setting up to here;
    /// the layouts (three-up plan cards, stat tiles, the library's top bar) are not built for the
    /// sizes beyond it. Raise it only together with the layouts.
    static let typeLimit = DynamicTypeSize.accessibility1
    /// The largest text size for chrome drawn inside a fixed shape (rings, the timer, plan cards,
    /// charts, segmented bars) and for pinned bottom bars.
    static let denseTypeLimit = DynamicTypeSize.xxxLarge
    /// The largest text size inside drawn illustrations (the plan charts, the carousel).
    static let illustrationTypeLimit = DynamicTypeSize.xLarge

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .serif, weight: .bold)
        static let title = Font.system(.title, design: .serif, weight: .bold)
        static let title2 = Font.system(.title2, design: .serif, weight: .bold)
        static let title3 = Font.system(.title3, design: .serif, weight: .semibold)
        static let timer = Font.system(size: 56, weight: .semibold, design: .rounded)
        static let bigNumber = Font.system(size: 44, weight: .bold, design: .serif)
        static let stat = Font.system(.title2, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let subheadline = Font.system(.subheadline)
        static let caption = Font.system(.footnote)
        static let label = Font.system(.caption, design: .rounded, weight: .semibold)
        static let badge = Font.system(.caption2, design: .rounded, weight: .bold)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
