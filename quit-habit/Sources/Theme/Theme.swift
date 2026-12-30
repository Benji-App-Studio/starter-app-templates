import SwiftUI

/// The only place colors, spacing, radii and type are defined. A morning sky over soft hills:
/// pale blue pages, white cards, one cornflower accent, sunshine yellow for the daily check-in and
/// coral for challenges. Category tints colour goal icons only.
enum Theme {
    // MARK: Palette (light, dark)

    static let background = Color(light: 0xF2F6FC, dark: 0x0D1226)
    /// Cards and rows.
    static let surface = Color(light: 0xFFFFFF, dark: 0x182042)
    /// The docked wheel under quiz pages, tinted like the system keyboard.
    static let dock = Color(light: 0xE6EAF2, dark: 0x1C2347)
    /// Wells, tracks, unselected chips.
    static let sunken = Color(light: 0xE4EBF7, dark: 0x232C55)
    static let ink = Color(light: Palette.inkLight, dark: 0xEEF1FF)
    static let secondary = Color(light: 0x56607E, dark: 0xAAB3D6)
    static let muted = Color(light: 0x6B7493, dark: 0x8790B6)
    static let hairline = Color(light: 0x1B2444, dark: 0xEEF1FF, lightOpacity: 0.09, darkOpacity: 0.14)

    /// Cornflower: primary buttons, selection, progress. Set in `Config/App.xcconfig`.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The accent as small text on the page, darkened in light mode to keep 4.5:1.
    static let accentInk = Color(light: HexColor.mix(AppConfig.accentLight, towards: Palette.inkLight, by: 0.25), dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x0B1030)
    /// Not see-through: selected rows also stand on the sky.
    static let accentWash = surface.mix(with: accent, by: 0.12)

    /// Sunshine: the daily check-in pill, week dots, statistics.
    static let sun = Color(light: 0xFFC93C, dark: 0xFFD25E)
    static let onSun = Color(light: 0x3A2A00, dark: 0x2A1E00)
    /// Sunshine as title text on the page: deep amber in light mode for 4.5:1, the sun itself in dark.
    static let sunInk = Color(light: 0x8A5A00, dark: 0xFFD25E)
    /// Coral: challenges and the "I feel like smoking" button's partner tiles.
    static let coral = Color(light: 0xE8624C, dark: 0xFF8D78)
    /// Coral as small text on the page: deepened in light mode for 4.5:1.
    static let coralInk = Color(light: HexColor.mix(0xE8624C, towards: Palette.inkLight, by: 0.3), dark: 0xFF8D78)
    /// Labels on a coral or mint fill: deep tones, since white falls short of 4.5:1 on both.
    static let onCoral = Color(light: 0x2A0A04, dark: 0x2A0A04)
    /// Mint: success, money.
    static let mint = Color(light: 0x1E9E74, dark: 0x4FD6A6)
    /// Mint as small text on the page: deepened in light mode for 4.5:1.
    static let mintInk = Color(light: 0x13744F, dark: 0x4FD6A6)
    static let onMint = Color(light: 0x062A1D, dark: 0x062A1D)
    static let lilac = Color(light: 0x7B5CD6, dark: 0xB59CFF)
    static let danger = Color(light: 0xC0392B, dark: 0xFF7A6B)
    static let dangerWash = danger.opacity(0.12)
    /// The green of the "disgust" face, for its bar.
    static let olive = Color(light: 0x8FA83A, dark: 0xB4CC63)
    /// The line that joins the Diary's entries.
    static let rail = Color(light: 0xCDD7EA, dark: 0x34406F)

    /// Round buttons and small labels that lie on the sky.
    static let onSky = Color(light: 0xFFFFFF, dark: 0x1C2654, lightOpacity: 0.82, darkOpacity: 0.82)

    static let shadowContact = Color(light: 0x1B2444, dark: 0x000000, lightOpacity: 0.06, darkOpacity: 0.5)
    static let shadowAmbient = Color(light: 0x1B2444, dark: 0x000000, lightOpacity: 0.06, darkOpacity: 0.35)

    enum Palette {
        static let inkLight: UInt32 = 0x1B2444
    }

    enum Shadow {
        static let contactRadius: CGFloat = 1
        static let contactY: CGFloat = 1
        static let ambientRadius: CGFloat = 18
        static let ambientY: CGFloat = 8
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Page edge to content, on every page.
        static let gutter: CGFloat = 20
        static let card: CGFloat = 16
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let progress: CGFloat = 4
    }

    enum Tracking {
        static let masthead: CGFloat = -0.6
    }

    enum Fade {
        static let disabled = 0.4
        static let busy = 0.5
        static let pressed = 0.85
        static let locked = 0.55
    }

    enum Scale {
        static let pressed = 0.97
        /// A chosen illustrated tile grows a touch.
        static let selected = 1.06
        static let hero = 0.5
        static let figure = 0.6
        static let title = 0.7
        static let label = 0.8
    }

    enum Radius {
        static let control: CGFloat = 12
        static let card: CGFloat = 22
        /// The sheet of cards that slides over the hills.
        static let sheet: CGFloat = 32
        static let chip: CGFloat = 12
        static let bubble: CGFloat = 16
        /// The speaker's name tag on a chat bubble.
        static let tag: CGFloat = 10
        static let brandMark: CGFloat = 12
    }

    enum Size {
        static let primaryButton: CGFloat = 56
        /// The compact centred pill every flow page ends on ("Continue", "Next", "Done").
        static let flowButton: CGFloat = 46
        static let flowButtonMinWidth: CGFloat = 132
        /// Outlined inputs and answer rows.
        static let field: CGFloat = 50
        static let tapTarget: CGFloat = 44
        static let answerRow: CGFloat = 50
        static let symbol: CGFloat = 24
        static let meter: CGFloat = 6
        static let settingsWell: CGFloat = 32
        static let settingsRow: CGFloat = 56
        static let mascotHead: CGFloat = 76
        static let bubbleTail: CGFloat = 10
        static let brandMark: CGFloat = 44
        static let valueTile: CGFloat = 52
        static let reassuranceArt: CGFloat = 56
        static let planRow: CGFloat = 62
        static let planCheck: CGFloat = 26
        static let listRing: CGFloat = 12
        static let listSymbol: CGFloat = 24
        static let paywallArt: CGFloat = 104
        /// The short rule under the paywall title.
        static let titleRule: CGFloat = 3
        /// The quiz progress bar at the top edge.
        static let topBar: CGFloat = 4
        static let hero: CGFloat = 220
        static let heroLarge: CGFloat = 280
        static let tile: CGFloat = 64
        static let face: CGFloat = 56
        static let faceLarge: CGFloat = 76
        static let avatar: CGFloat = 52
        static let avatarLarge: CGFloat = 132
        static let trophy: CGFloat = 72
        static let trophyLarge: CGFloat = 170
        static let weatherArt: CGFloat = 104
        static let trophyMedium: CGFloat = 104
        /// How far under its place a trophy starts.
        static let sunrise: CGFloat = 760
        static let tabBar: CGFloat = 64
        static let plusButton: CGFloat = 58
        static let weekDot: CGFloat = 34
        static let goalIcon: CGFloat = 40
        static let chart: CGFloat = 220
        static let historyBar: CGFloat = 10
        static let historyDot: CGFloat = 8
        static let historyWeather: CGFloat = 32
        /// The cloud edge a page rides in on, and how far past the screen it starts.
        static let crest: CGFloat = 64
        static let crestRoom: CGFloat = 90
        /// Progress: Nimbus on the hill, the hills under him, and how far the sheet slides over them.
        static let sceneMascot: CGFloat = 118
        static let sceneGround: CGFloat = 58
        static let sceneOverlap: CGFloat = 30
        /// Sky above the page, and how far down the sheet meets the clock.
        static let sceneSpare: CGFloat = 220
        static let sceneFold: CGFloat = 330
        static let trail: CGFloat = 78
        static let trailWalker: CGFloat = 40
        static let metricArt: CGFloat = 92
        static let figureArt: CGFloat = 38
        static let tabIcon: CGFloat = 26
        static let tabLabel: CGFloat = 16
        static let cravingSky: CGFloat = 168
        /// The line Pip follows in a breathing session.
        static let breathTrack: CGFloat = 150
        static let breathWalker: CGFloat = 58
        static let exploreCard: CGFloat = 160
        static let exploreArt: CGFloat = 96
        static let priceField: CGFloat = 130
        static let timelineRail: CGFloat = 28
        static let timelineNode: CGFloat = 14
        /// Diary: the face or icon on an entry card, and how far down the card its rail node sits.
        static let diaryGlyph: CGFloat = 48
        static let diaryNodeCenter: CGFloat = 26
        static let diaryCompactNodeCenter: CGFloat = 32
        static let filterChip: CGFloat = 36
        static let strengthDot: CGFloat = 8
        static let tagArt: CGFloat = 18
        static let emptyArt: CGFloat = 150
        static let badge: CGFloat = 22
        static let swatch: CGFloat = 40
    }

    enum Typeface {
        private static let bold = "Manrope-Bold"
        private static let medium = "Manrope-Medium"

        /// The smoke-free counter in the sky.
        static let hero = Font.custom(bold, size: 84, relativeTo: .largeTitle)
        static let numeral = Font.custom(bold, size: 44, relativeTo: .largeTitle)
        static let masthead = Font.custom(bold, size: 32, relativeTo: .largeTitle)
        static let display = Font.custom(bold, size: 30, relativeTo: .largeTitle)
        static let title = Font.custom(bold, size: 22, relativeTo: .title2)
        static let heading = Font.custom(bold, size: 18, relativeTo: .headline)
        static let figure = Font.custom(bold, size: 20, relativeTo: .title3)
        static let button = Font.custom(bold, size: 17, relativeTo: .headline)
        static let flowButton = Font.custom(bold, size: 16, relativeTo: .headline)
        /// The question in Nimbus's bubble.
        static let question = Font.custom(bold, size: 16, relativeTo: .headline)
        /// A typed answer: the name, a year, a number, a price.
        static let entry = Font.custom(bold, size: 24, relativeTo: .title2)
        /// Answer rows and chips.
        static let option = Font.custom(medium, size: 16, relativeTo: .callout)
        static let optionSelected = Font.custom(bold, size: 16, relativeTo: .callout)
        /// A guide's line in a chat bubble.
        static let chat = Font.custom(medium, size: 17, relativeTo: .body)
        /// "Back", "Close", "Not now": small quiet text buttons.
        static let quiet = Font.custom(medium, size: 14, relativeTo: .subheadline)
        static let label = Font.custom(medium, size: 16, relativeTo: .callout)
        static let labelStrong = Font.custom(bold, size: 16, relativeTo: .callout)
        static let small = Font.custom(bold, size: 13, relativeTo: .caption)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
    }
}
