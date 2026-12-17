import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. Dark is the hero look:
/// midnight ink pages with chunky colourful game tiles. Light keeps the same roles on warm cream.
/// One sunny-orange accent (Pip's fur) for actions and progress; each skill has its own colour.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, progress, selections.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and symbols on the accent.
    static let onAccent = Color(light: 0x2B1305, dark: 0x2B1305)
    /// A pale wash of the accent behind selected rows and pills.
    static let accentSoft = Color(light: 0xFFE5D4, dark: 0x3D2A28)
    /// Correct answers, done states.
    static let success = Color(light: 0x1F9D63, dark: 0x4ADE95)
    static let successSoft = Color(light: 0xD8F3E5, dark: 0x173A2C)
    /// Wrong answers, lives lost, destructive rows.
    static let danger = Color(light: 0xD93A3F, dark: 0xFF6B6F)
    static let dangerSoft = Color(light: 0xFBDDDD, dark: 0x3F1F27)
    /// Rewards: trophies, streak flame, best-value badge.
    static let gold = Color(light: 0xC98A00, dark: 0xFFC53D)
    static let goldSoft = Color(light: 0xFFF0C7, dark: 0x3A3020)
    static let onGold = Color(light: 0x2B1F00, dark: 0x2B1F00)
    /// Solid right / wrong fills that carry white text and symbols, the same in both appearances.
    static let successFill = Color(light: 0x16834F, dark: 0x16834F)
    static let dangerFill = Color(light: 0xC62F3B, dark: 0xC62F3B)
    /// Dark text on the white letter tiles of the game board.
    static let onTile = Color(light: 0x1E1B2E, dark: 0x1E1B2E)

    static let background = Color(light: 0xFFF7EC, dark: 0x12142B)
    /// The warm haze at the top of every page, behind the stars.
    static let glow = Color(light: 0xFFE3C7, dark: 0x2A2552)
    /// The darker under-layer of the chunky primary button, so it reads like a toy key.
    static let accentDeep = Color(light: 0xD9561A, dark: 0xC9622E)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1D2042)
    /// Fields, chips, the inside of cards.
    static let well = Color(light: 0xF6EDE0, dark: 0x272B55)
    static let ink = Color(light: 0x1E1B2E, dark: 0xF4F2FF)
    static let muted = Color(light: 0x6B6478, dark: 0xA9A6C7)
    static let track = Color(light: 0xEDE2D2, dark: 0x30355F)
    static let hairline = Color(light: 0xE8DCCB, dark: 0x30355F)
    /// The board games draw on: the same midnight in both appearances, so the colour words and
    /// lit cells read the same way in light and dark.
    static let board = Color(light: 0x1D2042, dark: 0x1D2042)
    static let boardCell = Color(light: 0x2C3163, dark: 0x2C3163)
    static let onBoard = Color(light: 0xF4F2FF, dark: 0xF4F2FF)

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
        static let tile: CGFloat = 28
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 12
        static let gauge: CGFloat = 8
    }

    /// The largest text size for chrome drawn inside a fixed shape (game boards, rings, the HUD) and
    /// for pinned bottom bars. Everything else grows freely.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    /// The largest text size inside the game boards, whose cells have a fixed size.
    static let boardTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        /// How far the primary button's under-layer shows below it; a press closes the gap.
        static let buttonDepth: CGFloat = 4
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 60
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 8
        static let heroArt: CGFloat = 220
        static let stepArt: CGFloat = 180
        /// Hero art at accessibility text sizes, so the words get the room.
        static let compactArt: CGFloat = 120
        static let smallArt: CGFloat = 96
        static let tileArt: CGFloat = 88
        static let thumb: CGFloat = 56
        static let answerHeight: CGFloat = 72
        static let choiceButton: CGFloat = 64
        static let ring: CGFloat = 168
        static let gauge: CGFloat = 64
        static let radar: CGFloat = 240
        static let badge: CGFloat = 64
        static let pathNode: CGFloat = 64
        static let letterTile: CGFloat = 52
        static let planCard: CGFloat = 88
    }

    /// SF Rounded throughout, so the app ships no font files. Every style scales with Dynamic Type.
    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded).weight(.heavy)
        /// Onboarding, paywall and end-of-round headlines, with one phrase in the accent.
        static let hero = Font.system(.title, design: .rounded).weight(.heavy)
        /// The label on the chunky primary button.
        static let button = Font.system(.headline, design: .rounded).weight(.heavy)
        static let title = Font.system(.title, design: .rounded).weight(.bold)
        static let title2 = Font.system(.title2, design: .rounded).weight(.bold)
        static let title3 = Font.system(.title3, design: .rounded).weight(.semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let small = Font.system(.caption)
        static let badge = Font.system(.caption, design: .rounded).weight(.bold)
        static let stat = Font.system(.title2, design: .rounded).weight(.bold)
        static let score = Font.system(.largeTitle, design: .rounded).weight(.heavy)
        /// The big prompt on a game board: the colour word, the sum, the sequence.
        static let prompt = Font.system(size: 44, weight: .heavy, design: .rounded)
        static let answer = Font.system(.title, design: .rounded).weight(.bold)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
