import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. A warm ivory page, white
/// cards, one terracotta for actions and selection, sage for what is done, and soft tints behind
/// art. Dark keeps the same roles on espresso.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, selection, progress.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A1410)
    /// A pale wash of the accent behind selected rows and chips.
    static let accentSoft = Color(light: 0xF8E4DB, dark: 0x3A241D)
    /// Completed tasks, streaks and "saved" marks. Never decoration.
    static let sage = Color(light: 0x4F7A5B, dark: 0x8FBF9B)
    static let sageSoft = Color(light: 0xE3EEE4, dark: 0x1F2D24)
    /// Points and badges.
    static let gold = Color(light: 0xB27A10, dark: 0xF0BE5A)
    static let goldSoft = Color(light: 0xFBEFD3, dark: 0x3A2E14)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    static let background = Color(light: 0xFAF6F1, dark: 0x171210)
    static let surface = Color(light: 0xFFFFFF, dark: 0x221B18)
    /// Fields and the inside of cards.
    static let well = Color(light: 0xF3ECE4, dark: 0x2C2420)
    static let ink = Color(light: 0x2A1F1E, dark: 0xF4ECE6)
    static let muted = Color(light: 0x6F615D, dark: 0xB3A49D)
    static let track = Color(light: 0xEDE4DA, dark: 0x362C27)
    static let hairline = Color(light: 0xE6DCD2, dark: 0x3A2F2A)
    /// The paper behind every illustration. The art was painted on this cream, so it stays light
    /// in dark mode too and the picture always reads.
    static let paper = Color(light: 0xF7EBDD, dark: 0xEFE0CF)
    /// White text and controls over full-bleed art.
    static let onArt = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    static let scrim = Color(light: 0x1B1210, dark: 0x000000)
    /// The camera screen and the letterbox behind full-screen art are black in both appearances.
    static let camera = Color(light: 0x000000, dark: 0x000000)
    /// The dark page behind a badge just earned, in both appearances.
    static let stage = Color(light: 0x241915, dark: 0x140E0C)
    /// Dark text on a white control over art.
    static let inkOnArt = Color(light: 0x1B1210, dark: 0x1B1210)

    enum Spacing {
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
        static let row: CGFloat = 18
        static let card: CGFloat = 24
        static let sheet: CGFloat = 32
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 8
        static let chart: CGFloat = 3
    }

    /// The largest text size for chrome drawn inside a fixed shape (rings, tiles, the day strip)
    /// and for pinned bottom bars, so a bar never covers the content.
    static let denseTypeLimit = DynamicTypeSize.accessibility1
    /// The largest text size inside drawn illustrations and sample cards.
    static let illustrationTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 72
        /// A painted icon at the start of an answer row.
        static let optionIcon: CGFloat = 48
        /// The single-value answer box on the name and age questions.
        static let answerField: CGFloat = 96
        /// The white part of a stat tile, under its title band.
        static let statValue: CGFloat = 56
        /// A painted icon in a diary grid.
        static let diaryIcon: CGFloat = 56
        /// How much of the paywall's sample portraits shows above the page.
        static let paywallHero: CGFloat = 190
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        /// The margin inside an icon well around a painted icon, as a share of the well.
        static let iconInset: CGFloat = 0.14
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 6
        static let heroArt: CGFloat = 280
        static let stepArt: CGFloat = 200
        static let smallArt: CGFloat = 96
        static let thumb: CGFloat = 56
        static let benefitIcon: CGFloat = 48
        static let areaBubble: CGFloat = 72
        static let areaFace: CGFloat = 190
        static let targetCircle: CGFloat = 76
        static let dayChip: CGFloat = 40
        /// One day in the Today tab's week strip.
        static let weekDay: CGFloat = 70
        static let programCard: CGFloat = 420
        /// The height of the pose at the top of a programme card.
        static let programArt: CGFloat = 250
        /// The Start button inside a card.
        static let cardButton: CGFloat = 48
        static let courseCard: CGFloat = 150
        static let recipeCard: CGFloat = 150
        static let tipCard: CGFloat = 260
        static let playerControl: CGFloat = 68
        static let countdown: CGFloat = 140
        static let photoRing: CGFloat = 190
        static let shutter: CGFloat = 76
        static let chart: CGFloat = 160
        static let badge: CGFloat = 72
        static let medal: CGFloat = 200
        static let avatar: CGFloat = 64
        static let nutritionRing: CGFloat = 72
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .serif, weight: .semibold)
        static let title = Font.system(.title, design: .serif, weight: .semibold)
        static let title2 = Font.system(.title2, design: .serif, weight: .semibold)
        static let title3 = Font.system(.title3, design: .serif, weight: .semibold)
        static let bigNumber = Font.system(size: 56, weight: .semibold, design: .serif)
        static let stat = Font.system(.title2, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let badge = Font.system(.caption, design: .rounded).weight(.bold)
    }

    /// Press feedback: every tappable card and button dims and settles a little, no movement.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    static let disabledOpacity: Double = 0.4
}
