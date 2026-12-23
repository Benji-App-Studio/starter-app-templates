import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. Dark is designed first: a
/// forge at night. Graphite page, steel cards, one ember accent for the squeeze and every action,
/// cool steel blue for the release, green for "done" and "after", red for "before". Light keeps the
/// same roles on warm bone paper.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, the squeeze, selections.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and symbols on the accent: white on the deep light-mode ember, near-black on the bright one.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x160904)
    /// A wash of the accent behind selected cards and chips.
    static let accentSoft = Color(light: 0xF8E2D8, dark: 0x33190E)
    /// The release phase, rest days and calm states.
    static let steel = Color(light: 0x2F6A94, dark: 0x7FB6DE)
    static let steelSoft = Color(light: 0xDCE9F2, dark: 0x14242F)
    /// Done, "Yes", the "after" column.
    static let positive = Color(light: 0x1E8650, dark: 0x4FD38D)
    static let positiveSoft = Color(light: 0xDDF1E5, dark: 0x12291D)
    static let onPositive = Color(light: 0xFFFFFF, dark: 0x06180E)
    /// "No", the "before" column, destructive rows.
    static let negative = Color(light: 0xC43A34, dark: 0xFF6259)
    static let negativeSoft = Color(light: 0xF8DEDC, dark: 0x301513)
    /// Stars, the offer ribbon, streak flames.
    static let gold = Color(light: 0xA8700A, dark: 0xFFC65A)
    static let goldSoft = Color(light: 0xF6EBD2, dark: 0x30260F)
    static let onGold = Color(light: 0xFFFFFF, dark: 0x1C1403)

    /// The fixed dark plinth behind every illustration, so the bronze art reads the same in light
    /// and dark appearance. Text on it uses `onStage`.
    static let stage = Color(light: 0x0B0D10, dark: 0x0B0D10)
    static let onStage = Color(light: 0xF3F1EC, dark: 0xF3F1EC)
    static let background = Color(light: 0xF4F1EC, dark: 0x0B0D10)
    static let surface = Color(light: 0xFFFFFF, dark: 0x15181D)
    /// Fields, chips, icon wells and the inside of cards.
    static let well = Color(light: 0xEBE7E0, dark: 0x1F232A)
    static let ink = Color(light: 0x14161A, dark: 0xF3F1EC)
    static let muted = Color(light: 0x5B616A, dark: 0xA3A9B3)
    static let faint = Color(light: 0x8C9199, dark: 0x6C727C)
    static let track = Color(light: 0xE1DCD4, dark: 0x262B33)
    static let hairline = Color(light: 0xDED9D0, dark: 0x262B33)
    /// Dimmed backdrop behind dialogs drawn over a full-screen page.
    static let scrim = Color.black.opacity(0.55)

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
        static let small: CGFloat = 10
        static let row: CGFloat = 14
        static let card: CGFloat = 20
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 10
    }

    /// The largest text size for chrome drawn inside a fixed shape (the pulse, rings, day cells,
    /// plan tiles) and for pinned bottom bars. Everything else grows freely.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    /// The largest text size inside drawn illustrations (before/after bars, comparison table).
    static let illustrationTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 60
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 6
        static let heroArt: CGFloat = 240
        static let stepArt: CGFloat = 200
        static let smallArt: CGFloat = 96
        static let thumb: CGFloat = 72
        static let cover: CGFloat = 160
        static let pulse: CGFloat = 264
        static let ring: CGFloat = 132
        static let dayCell: CGFloat = 40
        static let chart: CGFloat = 150
        /// How far a pinned bar's colour fades over the content it sits on.
        static let fade: CGFloat = 28
        /// Art thumbnails on plan rows, set tiles and article rows.
        static let planThumb: CGFloat = 60
        /// The small floating cut-out objects (bell, medal, flame).
        static let object: CGFloat = 132
        /// One tile of the player's set strip.
        static let setTile: CGFloat = 56
        /// The featured article cover on Learn.
        static let feature: CGFloat = 210
        /// A cover in the two-column article grid.
        static let gridCover: CGFloat = 120
        static let answerTile: CGFloat = 132
        static let ageArt: CGFloat = 172
        static let bodyArt: CGFloat = 190
    }

    /// SF with a condensed heavy display face for headlines and numbers, so the app ships no font
    /// files. Every style scales with Dynamic Type.
    enum Typeface {
        static let display = Font.system(.largeTitle).weight(.heavy).width(.condensed)
        static let title = Font.system(.title).weight(.heavy).width(.condensed)
        static let title2 = Font.system(.title2).weight(.bold).width(.condensed)
        static let title3 = Font.system(.title3).weight(.semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let small = Font.system(.caption)
        static let badge = Font.system(.caption).weight(.bold)
        static let stat = Font.system(.title2).weight(.heavy).width(.condensed)
        /// The big seconds inside the pulse.
        static let timer = Font.system(size: 72, weight: .heavy).width(.condensed)
        /// The offer countdown and the percent on the plan loader.
        static let counter = Font.system(size: 48, weight: .heavy).width(.condensed)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
