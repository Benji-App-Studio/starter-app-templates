import SwiftUI

/// The only place colors, spacing, radii and type are defined. Night is the app's native state:
/// dark is designed first and light is its daytime version, not an inversion.
enum Theme {
    private static let night: UInt32 = 0x0B0A1A
    private static let day: UInt32 = 0xF4F2FB

    /// Play, the selected plan, the timer arc. Used rarely. Set in `Config/App.xcconfig`
    /// (ACCENT_LIGHT, ACCENT_DARK); every other accent tone below derives from it.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: night)
    static let background = Color(light: day, dark: night)
    static let surface = Color(light: 0xFFFFFF, dark: 0x16142B)
    static let surfaceRaised = Color(light: 0xECE9F8, dark: 0x201D3A)
    static let ink = Color(light: 0x14122A, dark: 0xECEAF7)
    static let secondary = Color(light: 0x4A4666, dark: 0xB4B0CC)
    static let muted = Color(light: 0x6F6B8A, dark: 0x8C88A8)
    static let hairline = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.1)
    /// Quiet fill for round controls and rows.
    static let veil = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.06)
    /// The moon: trial checks, stars, the "best value" tag. A warm gold that reads on the night sky.
    static let moon = Color(hex: 0xF2C46B)
    /// The night sky behind onboarding, the paywall and Dozy's tour: always dark, in both appearances.
    static let skyTop = Color(hex: 0x0D0B2B)
    static let skyBottom = Color(hex: 0x3B2675)
    static let onSky = Color.white
    static let onSkySecondary = Color.white.opacity(0.72)
    /// Answer cards and plan rows on the sky: a faint white fill with a hairline edge.
    static let skyCard = Color.white.opacity(0.07)
    static let skyStroke = Color.white.opacity(0.16)
    /// Tile behind each sound icon: a soft sand that suits the painted icons in both appearances.
    static let tile = Color(light: 0xEFE6DA, dark: 0x2A2547)

    /// Rows that delete data. Paired with a trash symbol and a confirm, never colour alone.
    static let danger = Color(light: 0xB3261E, dark: 0xFF9B8F)

    /// A control that cannot be used yet.
    static let disabledOpacity: Double = 0.4

    /// Line widths for hairlines, selected edges and the chart grid.
    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
        static let gridDash: [CGFloat] = [2, 4]
        /// The outline of an empty slot: tonight's planned night, a mix not saved yet.
        static let slotDash: [CGFloat] = [4, 4]
    }

    /// Press and hold feedback: a slight dim and settle, or a slight lift while a level is dragged.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.8
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let hero: CGFloat = 48
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let card: CGFloat = 20
        static let control: CGFloat = 14
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// The round arrow that moves the info pages of onboarding on.
        static let arrowButton: CGFloat = 64
        /// A sound's rounded tile in the grid and in the mixer row.
        static let soundTile: CGFloat = 72
        static let mixerTile: CGFloat = 52
        /// A cover in Home's and Sleep's carousels.
        static let coverCard: CGFloat = 168
        static let categoryCircle: CGFloat = 76
        static let miniCover: CGFloat = 36
        static let avatar: CGFloat = 40
        /// Dozy on the onboarding and tour pages.
        static let mascot: CGFloat = 220
        static let quality: CGFloat = 168
        static let weekBar: CGFloat = 96
        static let ruler: CGFloat = 72
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        /// The paywall's Restore/Terms/Privacy row; onboarding reserves the same height under its button.
        static let linksRow: CGFloat = 44
        static let roundButton: CGFloat = 48
        static let playButton: CGFloat = 76
        static let symbolColumn: CGFloat = 28
        /// Screen titles, before Dynamic Type scaling.
        static let masthead: CGFloat = 34
    }

    enum Typeface {
        /// Onboarding, paywall and tour headlines: rounded and bold, the voice of the night pages.
        static let hero = Font.system(.title, design: .rounded, weight: .bold)
        static let greeting = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let cardTitle = Font.system(.headline, design: .rounded, weight: .semibold)
        static let kicker = Font.system(.subheadline, design: .rounded, weight: .semibold)
        static let clock = Font.system(size: 64, weight: .light, design: .rounded)
        static let title = Font.system(.title2, weight: .light)
        static let statValue = Font.system(.title, weight: .light)
        static let headline = Font.system(.body, weight: .medium)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        /// Section titles inside a screen: the masthead's expanded width at a reading size.
        static let section = Font.system(.title3, weight: .light).width(.expanded)

        /// Screen titles: SF Pro expanded, light. Wide, airy letters for a slow, dark room.
        /// `size` comes from a `@ScaledMetric`.
        static func masthead(_ size: CGFloat) -> Font {
            .system(size: size, weight: .light).width(.expanded)
        }

    }

}
