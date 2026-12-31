import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. Light is designed first: a
/// warm cream page, white cards, one coral-rust accent for actions and progress, mint (Biscuit's
/// bandana) for done and calm states, and caramel for rewards. Dark keeps the roles on warm brown.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, progress, selections.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and symbols on the accent: white on coral, dark brown on the lighter dark-mode coral.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A1206)
    /// A pale wash of the accent behind selected rows, chips and pills.
    static let accentSoft = Color(light: 0xFBE6DC, dark: 0x3A2219)
    /// Done, mastered, calm. Ink on mint reads at about 10:1.
    static let mint = Color(light: 0x2E8A66, dark: 0x6FD3AE)
    static let mintSoft = Color(light: 0xD9F2E7, dark: 0x1B3A2F)
    /// The shaded edge under the stones on My plan.
    static let mintEdge = Color(light: 0x1F6B4E, dark: 0x3C9A7B)
    static let accentEdge = Color(light: 0x9A3F1D, dark: 0xB45F38)
    static let onMint = Color(light: 0xFFFFFF, dark: 0x0F2A20)
    /// Rewards: the level badge, stars, the "best value" badge.
    static let caramel = Color(light: 0xD48A36, dark: 0xE9A85E)
    static let caramelSoft = Color(light: 0xFAEBD7, dark: 0x3A2C1B)
    static let onCaramel = Color(light: 0x2A1606, dark: 0x2A1606)
    /// The commands section in onboarding, and the calming sounds.
    static let sky = Color(light: 0xDCEBFA, dark: 0x1B2A3A)
    static let skyInk = Color(light: 0x2D6CB0, dark: 0x8CBEF0)
    static let onSkyInk = Color(light: 0xFFFFFF, dark: 0x10202E)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    static let background = Color(light: 0xFBF6EE, dark: 0x17130F)
    static let surface = Color(light: 0xFFFFFF, dark: 0x231D18)
    /// Fields, chips and the inside of cards.
    static let well = Color(light: 0xF3ECE1, dark: 0x2E2721)
    static let ink = Color(light: 0x2A211A, dark: 0xF5EEE6)
    static let muted = Color(light: 0x6E6258, dark: 0xB2A79C)
    static let track = Color(light: 0xEDE3D5, dark: 0x3A322B)
    static let hairline = Color(light: 0xE7DCCD, dark: 0x3A322B)
    /// The warm yellow of the facts in onboarding and the passport's foil.
    static let sun = Color(light: 0xFFD27A, dark: 0xFFD27A)
    static let onSun = Color(light: 0x3A2306, dark: 0x3A2306)

    /// Biscuit's bandana when it is pulled over the whole screen, and the shade in its folds.
    static let cloth = Color(light: 0x7FCFB0, dark: 0x2F6B57)
    static let clothFold = Color(light: 0x57B494, dark: 0x245445)
    /// The passport's cover, and the back of its pages.
    static let passport = Color(light: 0x2A7D63, dark: 0x1D5846)
    static let paperBack = Color(light: 0xF4ECDF, dark: 0x2E2721)
    /// The wood between the house and the park in Biscuit's scenes, and the sand of the trail on My plan.
    static let doorPost = Color(light: 0xC98D55, dark: 0x5A4030)
    static let sand = Color(light: 0xF1DFC3, dark: 0x352B22)
    static let sandEdge = Color(light: 0xE3CBA6, dark: 0x463A2E)

    /// The faint bones scattered on the page behind the quieter screens.
    static let bone = Color(light: 0xF2E6D6, dark: 0x221B16)
    /// The one soft shadow: under selected answers, the segment pill and floating cards.
    static let shadow = Color(light: 0x5A3A1E, dark: 0x000000).opacity(0.10)
    /// Outlines of unselected answers, chips and tiles (stronger than the hairline).
    static let outline = Color(light: 0xD9CBB9, dark: 0x4A4038)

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
        static let sheet: CGFloat = 30
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let path: CGFloat = 6
    }

    /// The largest text size for chrome drawn inside a fixed shape (the timer ring, the clicker,
    /// path nodes, the stats strip) and for pinned bottom bars. Everything else grows freely.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    /// The largest text size inside drawn illustrations (onboarding value pages, the passport).
    static let illustrationTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        /// The round header buttons (back, close, collapse).
        static let chrome: CGFloat = 36
        /// The pill segmented control.
        static let segment: CGFloat = 40
        static let optionHeight: CGFloat = 64
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 28
        static let chipCheck: CGFloat = 22
        static let progressBar: CGFloat = 8
        static let loaderBar: CGFloat = 6
        static let levelBar: CGFloat = 14
        /// The height of a callout's pointer; it is twice as wide.
        static let pointer: CGFloat = 12
        /// Biscuit above the clicker.
        static let courseHeroArt: CGFloat = 200
        static let lessonDisc: CGFloat = 44
        static let lessonRow: CGFloat = 76
        static let settingsRow: CGFloat = 72
        static let floatingPill: CGFloat = 48
        static let tabBar: CGFloat = 62
        static let miniPlayer: CGFloat = 54
        /// The wheel picker on a bottom card, and the card's height.
        static let wheel: CGFloat = 216
        static let wheelSheet: CGFloat = 400
        /// The day circle in the calendar's week strip.
        static let dayDisc: CGFloat = 38
        static let stepArt: CGFloat = 160
        static let smallArt: CGFloat = 96
        static let thumb: CGFloat = 64
        static let avatar: CGFloat = 44
        static let bigAvatar: CGFloat = 112
        static let pathNode: CGFloat = 92
        static let clicker: CGFloat = 190
        static let clickerWidth: CGFloat = 320
        static let tile: CGFloat = 160
        static let genderTile: CGFloat = 164
        static let genderGlyph: CGFloat = 52
        static let factDisc: CGFloat = 60
        static let heartDisc: CGFloat = 32
        static let tileArt: CGFloat = 104
        static let tileWindow: CGFloat = 138
        static let crown: CGFloat = 26
        static let searchField: CGFloat = 48
        /// Biscuit's scene on top of a course, a command or an article, below the status bar.
        static let scene: CGFloat = 262
        static let sceneSmall: CGFloat = 180
        static let articleArt: CGFloat = 176
        static let valueLine: CGFloat = 52
        static let bowl: CGFloat = 84
        static let trailDog: CGFloat = 104
        static let routeMap: CGFloat = 340
        static let stamp: CGFloat = 104
        static let tally: CGFloat = 72
        static let searchArt: CGFloat = 54
        static let walkScene: CGFloat = 170
        static let heroTile: CGFloat = 196
        /// The full-width Troubleshooting tile, Biscuit on it, and its progress bar.
        static let wideTile: CGFloat = 136
        static let wideTileArt: CGFloat = 108
        static let planTile: CGFloat = 132
        static let map: CGFloat = 260
        static let chart: CGFloat = 140
        /// The centred card that replaces alerts and small sheets.
        static let centeredCard: CGFloat = 320
        static let cardArt: CGFloat = 110
    }

    /// SF Rounded throughout, so the app ships no font files. Every style scales with Dynamic Type.
    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded).weight(.bold)
        static let title = Font.system(.title, design: .rounded).weight(.bold)
        static let title2 = Font.system(.title2, design: .rounded).weight(.bold)
        static let title3 = Font.system(.title3, design: .rounded).weight(.semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let small = Font.system(.caption)
        static let badge = Font.system(.caption, design: .rounded).weight(.bold)
        static let segment = Font.system(.subheadline, design: .rounded).weight(.semibold)
        /// Typed answers in onboarding (name, breed): large, on a single rule.
        static let field = Font.system(.title, design: .rounded).weight(.semibold)
        static let stat = Font.system(.title2, design: .rounded).weight(.bold)
        static let timer = Font.system(size: 54, weight: .heavy, design: .rounded)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// The dimmed screen behind a centred card. Black in both modes, so it reads as a dim, not a tint.
    static let scrimOpacity: Double = 0.4

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
