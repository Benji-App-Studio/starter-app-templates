import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. Tonic is always dark, like a
/// stage at night: near-black pages, graphite cards and one electric-cyan accent that glows on the
/// dial. Green means in tune; amber means close; hot red means far off.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_DARK). Buttons, the needle, selections.
    static let accent = Color(hex: AppConfig.accentDark)
    /// Text and symbols on the accent.
    static let onAccent = Color(hex: 0x00161C)
    /// A pale wash of the accent behind selected rows and chips.
    static let accentSoft = Color(hex: 0x0E2A33)
    /// In tune, correct answers, done states.
    static let success = Color(hex: 0x4DFFA6)
    static let successSoft = Color(hex: 0x0F2E22)
    static let onSuccess = Color(hex: 0x00200F)
    /// Close to pitch.
    static let warning = Color(hex: 0xFFB547)
    /// Far off pitch, wrong answers, destructive rows.
    static let danger = Color(hex: 0xFF4D6D)
    static let dangerSoft = Color(hex: 0x3A1520)
    /// The chord game's "Learn" levels and the lesson cards' second colour.
    static let violet = Color(hex: 0x9B5CFF)
    static let violetDeep = Color(hex: 0x2A1650)
    /// The chord game's "Practice" levels and the streak flame.
    static let ember = Color(hex: 0xFF8A3D)
    static let emberDeep = Color(hex: 0x3A2212)
    /// Stars, best-value badge, Pro.
    static let gold = Color(hex: 0xFFC93D)
    static let onGold = Color(hex: 0x2B1F00)
    /// A second neon for glows and the instrument dots.
    static let magenta = Color(hex: 0xFF3DCB)

    static let background = Color(hex: 0x07080C)
    static let surface = Color(hex: 0x12141C)
    /// Fields, chips, the inside of cards, string buttons.
    static let well = Color(hex: 0x1C1F2A)
    static let ink = Color(hex: 0xF2F5FA)
    static let muted = Color(hex: 0x8C92A4)
    static let track = Color(hex: 0x262A38)
    static let hairline = Color(hex: 0x2A2E3D)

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
        static let dial: CGFloat = 3
        static let needle: CGFloat = 4
        static let ring: CGFloat = 12
    }

    /// The largest text size for chrome drawn inside a fixed shape (the dial, chord diagrams, the
    /// metronome ring) and for pinned bottom bars. Everything else grows freely.
    static let denseTypeLimit = DynamicTypeSize.accessibility1
    /// The largest size for labels inside fixed boxes such as string buttons and answer tiles.
    static let boxTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let check: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let progressBar: CGFloat = 6
        static let stringButton: CGFloat = 48
        static let dialHeight: CGFloat = 190
        static let headstockHeight: CGFloat = 300
        static let slideArt: CGFloat = 330
        static let instrumentTile: CGFloat = 150
        static let chordDiagram: CGFloat = 220
        static let smallDiagram: CGFloat = 120
        static let answerTile: CGFloat = 76
        static let metronomeRing: CGFloat = 240
        static let playButton: CGFloat = 120
        static let courseArt: CGFloat = 180
        static let lessonIcon: CGFloat = 52
        static let levelIcon: CGFloat = 44
        static let badge: CGFloat = 96
        static let thumb: CGFloat = 56
        /// The disc behind a glossy illustration (microphone, bell, trophy).
        static let artBadge: CGFloat = 200
        /// A course photo card on Learn.
        static let courseCard: CGFloat = 240
        /// The full-bleed photo at the top of the first slide, as a share of the screen height.
        static let heroShare: CGFloat = 0.56
        /// The side boxes of the metronome display (time signature, TAP).
        static let panelSide: CGFloat = 76
        /// How far the scroll fade reaches from the top edge: the status bar plus the back button row.
        static let topScrim: CGFloat = 124
    }

    /// SF Pro with SF Rounded for big numbers and note letters. Every style scales with Dynamic Type.
    enum Typeface {
        static let display = Font.system(.largeTitle).weight(.bold)
        static let title = Font.system(.title).weight(.bold)
        static let title2 = Font.system(.title2).weight(.bold)
        static let title3 = Font.system(.title3).weight(.semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let small = Font.system(.caption)
        static let badge = Font.system(.caption2).weight(.heavy)
        static let overline = Font.system(.caption).weight(.bold)
        /// The detected note on the dial and the chord name in the game.
        static let note = Font.system(size: 64, weight: .heavy, design: .rounded)
        static let bigNumber = Font.system(size: 72, weight: .bold, design: .rounded)
        static let stat = Font.system(.title2, design: .rounded).weight(.bold)
        static let answer = Font.system(.largeTitle, design: .rounded).weight(.heavy)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
    /// How strong the neon glow is behind lit parts.
    static let glowRadius: CGFloat = 12
}

extension Color {
    /// A fixed colour from 0xRRGGBB. The app has one appearance, so no light variant is needed.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
