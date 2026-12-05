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
    static let onMint = Color(light: 0xFFFFFF, dark: 0x0F2A20)
    /// Rewards: the level badge, stars, the "best value" badge.
    static let caramel = Color(light: 0xD48A36, dark: 0xE9A85E)
    static let caramelSoft = Color(light: 0xFAEBD7, dark: 0x3A2C1B)
    static let onCaramel = Color(light: 0x2A1606, dark: 0x2A1606)
    /// The blue section page in onboarding and the sleep and relaxation tiles.
    static let sky = Color(light: 0xDCEBFA, dark: 0x1B2A3A)
    static let skyInk = Color(light: 0x2D6CB0, dark: 0x8CBEF0)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    static let background = Color(light: 0xFBF6EE, dark: 0x17130F)
    static let surface = Color(light: 0xFFFFFF, dark: 0x231D18)
    /// Fields, chips and the inside of cards.
    static let well = Color(light: 0xF3ECE1, dark: 0x2E2721)
    static let ink = Color(light: 0x2A211A, dark: 0xF5EEE6)
    static let muted = Color(light: 0x6E6258, dark: 0xB2A79C)
    static let track = Color(light: 0xEDE3D5, dark: 0x3A322B)
    static let hairline = Color(light: 0xE7DCCD, dark: 0x3A322B)
    /// The peach fill behind section openers in onboarding.
    static let hero = Color(light: 0xFCE3D3, dark: 0x3B2418)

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
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 14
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
        static let optionHeight: CGFloat = 60
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 8
        static let heroArt: CGFloat = 220
        static let stepArt: CGFloat = 160
        static let smallArt: CGFloat = 96
        static let thumb: CGFloat = 64
        static let avatar: CGFloat = 44
        static let bigAvatar: CGFloat = 112
        static let pathNode: CGFloat = 92
        static let timerRing: CGFloat = 240
        static let clicker: CGFloat = 220
        static let tile: CGFloat = 148
        static let genderTile: CGFloat = 150
        static let planTile: CGFloat = 132
        static let map: CGFloat = 260
        static let chart: CGFloat = 140
        static let dayCell: CGFloat = 44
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
        static let stat = Font.system(.title2, design: .rounded).weight(.bold)
        static let timer = Font.system(.largeTitle, design: .rounded).weight(.heavy)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
        /// The clicker's inner button pressing in.
        static let clickerScale: CGFloat = 0.94
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
