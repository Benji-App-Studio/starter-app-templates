import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. A bright white page with navy
/// ink, a sky-blue accent for amounts, coral for streaks, and every drink in its own colour.
/// Dark mode keeps the same roles on a deep night-blue page.
enum Theme {
    /// Amounts, the goal card, selected rings. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The accent for small text on the page, darkened in light mode so it keeps 4.5:1.
    static let accentInk = Color(
        light: HexColor.mix(AppConfig.accentLight, towards: Palette.inkLight, by: 0.25),
        dark: HexColor.mix(AppConfig.accentDark, towards: 0xFFFFFF, by: 0.15)
    )
    /// A pale wash of the accent: unselected option buttons, the tip pill, chips.
    static let accentWash = Color(
        light: HexColor.mix(Palette.pageLight, towards: AppConfig.accentLight, by: 0.1),
        dark: HexColor.mix(Palette.pageDark, towards: AppConfig.accentDark, by: 0.18)
    )

    static let background = Color(light: Palette.pageLight, dark: Palette.pageDark)
    /// Rows, cards and sheets that sit on the page.
    static let surface = Color(light: 0xF3F6FA, dark: 0x172234)
    /// A card raised over a coloured page (the goal quiz).
    static let card = Color(light: 0xFFFFFF, dark: 0x1D2A3F)
    static let ink = Color(light: Palette.inkLight, dark: Palette.inkDark)
    static let secondary = Color(light: 0x5D6B80, dark: 0x9AA9BE)
    static let muted = Color(light: 0xB7C2D0, dark: 0x45526A)
    static let hairline = Color(light: 0xE3E8EF, dark: 0x27344A)

    /// The empty character the day's drinks fill.
    static let silhouette = Color(light: 0xEEF0F4, dark: 0x243044)
    /// The pill buttons (GET STARTED, DONE, Remind me): navy in light mode, pale in dark mode.
    static let button = Color(light: Palette.inkLight, dark: 0xE9F1FB)
    static let onButton = Color(light: 0xFFFFFF, dark: Palette.inkLight)
    static let coral = Color(light: 0xF2675A, dark: 0xFF8A7D)
    /// Warm yellow for trophies and tips; dark enough to read as large text on white.
    static let gold = Color(light: 0xB27A0C, dark: 0xF2BC4A)
    static let mint = Color(light: 0x1FAE8C, dark: 0x45D1AE)
    static let destructive = Color(light: 0xC8382B, dark: 0xF07B70)
    /// The goal quiz page: deep water with paler shapes drifting on it.
    static let quizPage = Color(light: 0x2D7FE0, dark: 0x163A6E)
    static let quizShape = Color.white.opacity(0.12)
    /// The answer capsules on the quiz page.
    static let quizRow = Color.white.opacity(0.14)
    static let onQuiz = Color.white
    /// The plan loader's dots and bars: deep blue to pale aqua, and a pink third row.
    static let loaderDeep = Color(light: 0x3A86E6, dark: 0x5A9BF0)
    static let loaderPale = Color(light: 0xA6E4F4, dark: 0x6CC6E0)
    static let loaderPink = Color(light: 0xE468A6, dark: 0xF08BBE)
    /// The scrim behind the units card in onboarding.
    static let scrim = Color.black.opacity(0.32)
    /// The round X: a solid grey disc with a white cross.
    static let closeFill = Color(light: 0xD3D7DE, dark: 0x3A4558)
    /// SKIP and other quiet top-corner actions.
    /// Fresh lime behind today's tips on Home, with its darker ink.
    static let lime = Color(light: 0xE4F4A6, dark: 0x2F3D14)
    /// A switch that is on, navy in light mode and the bright accent in dark mode.
    static let toggleOn = Color(light: Palette.inkLight, dark: 0x3E8EF0)
    static let limeInk = Color(light: 0x3E5A0E, dark: 0xD3EE86)
    static let limeChip = Color(light: 0x557F10, dark: 0x557F10)
    /// Grey for secondary lines on Home, softer than `secondary`.
    static let quietInk = Color(light: 0x6F7889, dark: 0x9AA6BA)
    static let quiet = Color(light: 0xAEB5C1, dark: 0x6B7891)
    /// The pink of sale badges and struck-through prices.
    static let sale = Color(light: 0xF0337A, dark: 0xFF5C96)
    static let confetti: [Color] = [
        Color(light: 0xF2675A, dark: 0xFF8A7D), Color(light: 0x2F8FF2, dark: 0x5AA9FF),
        Color(light: 0x1FAE8C, dark: 0x45D1AE), Color(light: 0xF5B82E, dark: 0xF8CB5E),
        Color(light: 0x9B6BE8, dark: 0xB794F6),
    ]

    enum Palette {
        static let pageLight: UInt32 = 0xFFFFFF
        static let pageDark: UInt32 = 0x0D1522
        static let inkLight: UInt32 = 0x13253F
        static let inkDark: UInt32 = 0xEAF2FB
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let gutter: CGFloat = 20
        /// The paywall's wider page margin.
        static let paywallGutter: CGFloat = 28
    }

    enum Radius {
        static let small: CGFloat = 10
        static let control: CGFloat = 16
        /// Answer rows in sheets.
        static let option: CGFloat = 18
        static let plan: CGFloat = 20
        static let settingsRow: CGFloat = 22
        static let rowIcon: CGFloat = 10
        static let settingsCard: CGFloat = 30
        static let cell: CGFloat = 12
        static let card: CGFloat = 24
        static let sheet: CGFloat = 32
        /// The reminders scene and other big illustrated cards.
        static let bubble: CGFloat = 33
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2.5
        static let plan: CGFloat = 3
        static let cup: CGFloat = 2
    }

    enum Opacity {
        static let disabled = 0.4
        static let pressed = 0.85
        static let faded = 0.3
    }

    enum Scale {
        static let hero = 0.5
        static let line = 0.7
        static let pressed = 0.97
    }

    enum Size {
        static let pillButton: CGFloat = 56
        static let pillButtonLarge: CGFloat = 64
        static let pillButtonSmall: CGFloat = 40
        /// The fixed width of a single centred pill (GET STARTED, DONE in sheets).
        static let pillWidth: CGFloat = 200
        static let closeButton: CGFloat = 36
        static let hit: CGFloat = 44
        static let row: CGFloat = 56
        static let settingsRow: CGFloat = 60
        static let rowIcon: CGFloat = 34
        static let settingsCard: CGFloat = 150
        static let settingsArt: CGFloat = 140
        /// Leaves the card's top row clear above the art.
        static let settingsArtHeight: CGFloat = 88
        static let paywallHeroWidth: CGFloat = 260
        static let proBadge: CGFloat = 52
        static let trophy: CGFloat = 96
        /// Collection tiles are a little taller than wide.
        static let cellAspect: CGFloat = 0.83
        static let activeCheck: CGFloat = 40
        static let ratingCharacter: CGFloat = 270
        static let iconButton: CGFloat = 40
        /// The character on Home and in onboarding.
        static let heroCharacter: CGFloat = 340
        static let onboardingCharacter: CGFloat = 300
        /// Room for a step's heading, so the art below sits at the same height on every step.
        static let stepHeader: CGFloat = 48
        /// The drink under the character on the first-sip screen.
        static let firstSipSlot: CGFloat = 116
        static let firstSipHalo: CGFloat = 78
        static let introIcon: CGFloat = 60
        static let quizRow: CGFloat = 56
        static let wheelColumn: CGFloat = 96
        static let summaryRow: CGFloat = 62
        static let summaryRowWidth: CGFloat = 260
        static let quizCharacter: CGFloat = 132
        static let reminderCard: CGFloat = 320
        static let bannerHeight: CGFloat = 72
        static let bubbleTail = CGSize(width: 40, height: 20)
        /// A drink in Home's carousel.
        static let carouselCup: CGFloat = 50
        static let carouselItem: CGFloat = 70
        static let plusBadge: CGFloat = 18
        static let rowCup: CGFloat = 24
        /// The cup on the add-drink sheet.
        static let sheetCupWidth: CGFloat = 250
        static let sheetCupHeight: CGFloat = 340
        static let levelHandle: CGFloat = 44
        static let usualCup: CGFloat = 40
        static let collectionCell: CGFloat = 96
        static let avatar: CGFloat = 52
        static let featured: CGFloat = 110
        static let challengeArt: CGFloat = 150
        static let tipCardHeight: CGFloat = 400
        static let challengeCard: CGFloat = 140
        static let challengeCritter: CGFloat = 124
        static let tipThumb: CGFloat = 170
        static let tipStripWidth: CGFloat = 140
        /// Drinks list columns, shared by the header and the rows.
        static let sizeColumn: CGFloat = 64
        static let hydrationColumn: CGFloat = 60
        static let switchWidth: CGFloat = 51
        static let timeSheet: CGFloat = 390
        static let bottomPill: CGFloat = 60
        static let streakBadge: CGFloat = 40
        static let loaderRing: CGFloat = 250
        static let loaderFace: CGFloat = 64
        static let loaderBars: CGFloat = 160
        static let loaderBarHeight: CGFloat = 9
        static let loaderPercent: CGFloat = 44
        static let dayCell: CGFloat = 40
        static let swatch: CGFloat = 36
        static let keyHeight: CGFloat = 52
        static let paywallHero: CGFloat = 150
        static let planCard: CGFloat = 84
        static let planCheck: CGFloat = 26
        static let symbolColumn: CGFloat = 28
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title, design: .rounded, weight: .bold)
        static let title2 = Font.system(.title2, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let callout = Font.system(.callout, design: .rounded)
        static let subheadline = Font.system(.subheadline, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)
        static let caption2 = Font.system(.caption2, design: .rounded, weight: .bold)
        /// Small uppercase labels on pill buttons and cups (GET STARTED, WATER).
        static let label = Font.system(.subheadline, design: .rounded, weight: .heavy)
        /// The label on the big pill buttons (GET STARTED, + WATER).
        static let button = Font.system(.title3, design: .rounded, weight: .heavy)
        /// The label on the paywall's main button, in sentence case.
        static let buttonLarge = Font.system(.title2, design: .rounded, weight: .heavy)
        static let tinyLabel = Font.system(.caption2, design: .rounded, weight: .heavy)
        static let numeralHero = Font.system(.largeTitle, design: .rounded, weight: .bold).scaled(by: 1.25)
        /// The amount under the add sheet's cup.
        static let numeralSheet = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let numeralGiant = Font.system(.largeTitle, design: .rounded, weight: .medium).scaled(by: 1.7)
        static let numeral = Font.system(.title2, design: .rounded, weight: .bold)
        /// The goal on the quiz page, big and white.
        static let numeralQuiz = Font.system(.largeTitle, design: .rounded, weight: .bold).scaled(by: 1.9)
    }
}
