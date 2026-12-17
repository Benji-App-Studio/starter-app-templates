import SwiftUI

/// The only place colours, spacing, radii, sizes and type are defined. Dark is designed first: a
/// dim teal room that is easy on sore eyes. Deep teal page, slightly lifted cards, one teal accent
/// for every action, warm apricot for Plus and for an attack that is still going. The pain scale
/// keeps its own green-to-red ramp. Light keeps the same roles on warm cream paper.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, selections, the log button.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and symbols on the accent.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x06201C)
    /// A wash of the accent behind selected tiles and chips.
    static let accentSoft = Color(light: 0xDCEFE9, dark: 0x173A35)
    /// Plus, stars, and an attack that is still going.
    static let warm = Color(light: 0xB45530, dark: 0xF2A07B)
    static let warmSoft = Color(light: 0xFBE7DC, dark: 0x3A2419)
    static let onWarm = Color(light: 0xFFFFFF, dark: 0x2A1208)
    /// "Helped".
    static let positive = Color(light: 0x2C7A4B, dark: 0x6FD39A)
    static let positiveSoft = Color(light: 0xDDF0E4, dark: 0x16301F)
    /// Delete and "didn't help".
    static let negative = Color(light: 0xB83A2E, dark: 0xFF7A6B)
    static let negativeSoft = Color(light: 0xF7DEDA, dark: 0x3A1C18)

    /// The soft plate behind spot illustrations, the same in both appearances so the art reads.
    static let stage = Color(light: 0xE4F1EC, dark: 0x1C3532)
    static let background = Color(light: 0xF6F1EA, dark: 0x0E1B1A)
    static let surface = Color(light: 0xFFFFFF, dark: 0x172826)
    /// Fields, chips, icon wells and the inside of cards.
    static let well = Color(light: 0xEEE7DD, dark: 0x203533)
    /// The round plate behind an item's illustration on the log grids, and its picked state.
    static let plate = Color(light: 0xEFE8DD, dark: 0x25403C)
    static let plateSelected = Color(light: 0xD3ECE3, dark: 0x2B5A52)
    static let ink = Color(light: 0x13201F, dark: 0xEEF3F0)
    static let muted = Color(light: 0x53605D, dark: 0xA2B4AF)
    static let faint = Color(light: 0x7F8A87, dark: 0x6E817D)
    static let track = Color(light: 0xE4DCD1, dark: 0x27403C)
    static let hairline = Color(light: 0xE0D8CC, dark: 0x27403C)
    /// Dimmed backdrop behind dialogs drawn over a full-screen page.
    static let scrim = Color.black.opacity(0.55)

    /// The pain scale, 0 (none) to 10 (worst): green through yellow and orange to red. Used on the
    /// scale, the calendar and the charts, always next to the number so colour is never alone.
    static func pain(_ level: Int) -> Color {
        let clamped = Double(min(max(level, 0), 10))
        return Color(hue: (0.36 - clamped * 0.036), saturation: 0.62, brightness: 0.86)
    }

    /// Ink on a pain colour: dark on the light middle of the ramp, light on the deep red end.
    static func onPain(_ level: Int) -> Color {
        level >= 8 ? Color(white: 1) : Color(white: 0.08)
    }

    /// A day with an attack whose pain was not logged: neutral, so it never reads as "no pain".
    static let painUnlogged = Color(light: 0xC9C0B4, dark: 0x4A615D)
    static let onPainUnlogged = Color(light: 0x13201F, dark: 0xEEF3F0)

    /// Fixed colours for the printed doctor report: always light, whatever the phone's appearance.
    enum Print {
        static let page = Color(red: 1, green: 1, blue: 1)
        static let ink = Color(red: 0.08, green: 0.13, blue: 0.12)
        static let muted = Color(red: 0.36, green: 0.41, blue: 0.40)
        static let rule = Color(red: 0.86, green: 0.88, blue: 0.87)
        static let band = Color(red: 0.93, green: 0.96, blue: 0.95)
        static let accent = Color(red: 0.13, green: 0.46, blue: 0.42)
        static let pageSize = CGSize(width: 612, height: 792)
        static let margin: CGFloat = 40
        static let rowsPerPage = 13

        /// Fixed point sizes: a printed page does not follow Dynamic Type.
        static let title = Font.system(size: 20, weight: .bold, design: .rounded)
        static let pageTitle = Font.system(size: 14, weight: .bold, design: .rounded)
        static let stat = Font.system(size: 18, weight: .bold, design: .rounded)
        static let name = Font.system(size: 12, weight: .semibold)
        static let body = Font.system(size: 11)
        static let section = Font.system(size: 10, weight: .semibold)
        static let meta = Font.system(size: 10)
        static let item = Font.system(size: 9)
        static let table = Font.system(size: 8.5)
        static let tableHeader = Font.system(size: 8.5, weight: .semibold)
        static let small = Font.system(size: 8)
        static let axis = Font.system(size: 7)

        static let gapTight: CGFloat = 2
        static let gapLine: CGFloat = 3
        static let gapSmall: CGFloat = 4
        static let gapRow: CGFloat = 6
        static let gap: CGFloat = 8
        static let bandPadding: CGFloat = 10
        static let gapSection: CGFloat = 14
        static let gapColumn: CGFloat = 18
        static let bandRadius: CGFloat = 8
        static let ruleWidth: CGFloat = 1
        static let rowRuleWidth: CGFloat = 1
        /// The most x-axis labels a printed chart shows; the rest are skipped so they never overlap.
        static let maxAxisLabels = 5
        static let chartHeight: CGFloat = 110
        static let dateColumn: CGFloat = 96
        static let lengthColumn: CGFloat = 56
        static let painColumn: CGFloat = 28
        static let notesColumn: CGFloat = 150
        static let rowLines = 3
    }

    nonisolated enum Spacing {
        static let hair: CGFloat = 2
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
        static let tiny: CGFloat = 3
        static let small: CGFloat = 10
        static let row: CGFloat = 14
        static let card: CGFloat = 22
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let head: CGFloat = 2.5
        /// The ring round a picked item plate.
        static let ring: CGFloat = 3
    }

    /// The largest text size for chrome drawn inside a fixed shape (day cells, the tab bar, grid
    /// tiles) and for pinned bottom bars. Everything else grows freely.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    enum Size {
        static let welcomeArt: CGFloat = 336
        static let firstRecordArt: CGFloat = 160
        static let articleThumb: CGFloat = 90
        static let doseValue: CGFloat = 90
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let progressBar: CGFloat = 5
        static let heroArt: CGFloat = 240
        static let stepArt: CGFloat = 200
        static let smallArt: CGFloat = 112
        /// The character on the paywall banner.
        static let paywallArt: CGFloat = 124
        static let cover: CGFloat = 150
        static let dayCell: CGFloat = 40
        static let chart: CGFloat = 170
        static let tile: CGFloat = 96
        static let tileIcon: CGFloat = 26
        /// The illustration on an onboarding choice tile.
        static let tileArt: CGFloat = 72
        static let logButton: CGFloat = 64
        static let tabBar: CGFloat = 64
        static let painRow: CGFloat = 46
        static let face: CGFloat = 132
        static let head: CGFloat = 300
        static let thumb: CGFloat = 64
        static let dot: CGFloat = 8
        /// The round plate of an item on the log grids, and how much of it the picture fills.
        static let itemPlate: CGFloat = 78
        static let itemArtScale: CGFloat = 0.58
        /// The tick or dose badge on a picked plate.
        static let itemBadge: CGFloat = 24
        /// Small item pictures in a row, on the summary and record cards.
        static let miniArt: CGFloat = 30
        /// One step of the pain scale.
        static let painStep: CGFloat = 42
        /// The coloured number column of the pain scale.
        static let painNumberColumn: CGFloat = 54
        /// The ten-step pain bar and the face beside it on the record summary.
        static let painBar: CGFloat = 14
        static let summaryFace: CGFloat = 64
        /// The attack-free banner on Home and its resting figure.
        static let calmCard: CGFloat = 176
        static let calmArt: CGFloat = 150
        /// How many item pictures a summary row shows before "+n".
        static let miniArtLimit = 6
    }

    /// SF Rounded for headlines and numbers, so the app ships no font files and reads soft.
    /// Every style scales with Dynamic Type.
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
        static let stat = Font.system(.title, design: .rounded).weight(.bold)
        /// The pain number beside the face.
        static let painNumber = Font.system(size: 56, weight: .bold, design: .rounded)
    }

    /// Press feedback: every tappable card and button dims and settles a little.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    /// A coloured wash behind a symbol or a pill, from its own colour.
    static let tintOpacity: Double = 0.16
    /// The surface behind a badge laid over a picture.
    static let overlayOpacity: Double = 0.9
    static let disabledOpacity: Double = 0.4
    /// Unpicked tiles once the goal limit is reached.
    static let dimmedOpacity: Double = 0.45
}
