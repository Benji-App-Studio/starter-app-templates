import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together:
/// a warm paper day and a deep ink night, with a sunrise-orange accent.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1A0D05)
    static let accentSoft = Color(light: 0xFCE7DB, dark: 0x3A2318)
    static let mint = Color(light: 0x1C9A83, dark: 0x4FD1B5)
    static let mintSoft = Color(light: 0xDDF3EE, dark: 0x163A33)
    static let background = Color(light: 0xF6F4F0, dark: 0x0E1018)
    static let surface = Color(light: 0xFFFFFF, dark: 0x191C26)
    static let raised = Color(light: 0xEFECE6, dark: 0x232735)
    static let ink = Color(light: 0x1A1C24, dark: 0xEEF0F5)
    static let secondary = Color(light: 0x5B5F6C, dark: 0xA7ABBA)
    static let muted = Color(light: 0x7E8290, dark: 0x7A7E8E)
    static let hairline = Color(light: 0x1A1C24, dark: 0xEEF0F5).opacity(0.09)
    static let track = Color(light: 0x1A1C24, dark: 0xEEF0F5).opacity(0.08)
    static let danger = Color(light: 0xC8372D, dark: 0xFF6B5E)

    /// One color per metric, used by chips, charts and goal bars.
    enum Metric {
        static let steps = Theme.accent
        static let calories = Color(light: 0xD8435F, dark: 0xFF7090)
        static let distance = Color(light: 0x2D74D6, dark: 0x66A6FF)
        static let minutes = Theme.mint
        static let floors = Color(light: 0x7B52D6, dark: 0xA98BFF)
        static let weight = Color(light: 0x2E8C5A, dark: 0x5FCB8E)
    }

    /// Award tiers, from first steps to the rarest badges.
    enum Tier {
        static let bronze = Color(light: 0xC27A45, dark: 0xE09A64)
        static let silver = Color(light: 0x7D8796, dark: 0xB4BDCA)
        static let gold = Color(light: 0xD39A12, dark: 0xF2C14E)
        static let mint = Theme.mint
        static let locked = Color(light: 0xD9D5CE, dark: 0x2C3040)
    }

    /// The fixed paper and ink of the appearance swatches; they show a mode, so they never follow it.
    enum Swatch {
        static let paper = Color(light: 0xF6F4F0, dark: 0xF6F4F0)
        static let ink = Color(light: 0x0E1018, dark: 0x0E1018)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let control: CGFloat = 14
        static let card: CGFloat = 20
        /// Pill buttons are fully rounded.
        static let pill: CGFloat = 28
        /// Chart bars and week-strip columns.
        static let bar: CGFloat = 4
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// Smallest tap target.
        static let tap: CGFloat = 44
        static let avatar: CGFloat = 40
        static let ring: CGFloat = 232
        static let ringLine: CGFloat = 20
        static let badge: CGFloat = 76
        static let mascotHero: CGFloat = 220
        static let mascotSmall: CGFloat = 96
        static let chart: CGFloat = 200
        static let iconTile: CGFloat = 36
        /// The tinted symbol tile on list rows (workouts, challenges).
        static let rowIcon: CGFloat = 48
        /// A symbol column in a list of figures.
        static let glyphColumn: CGFloat = 24
        /// Label and value columns in the Active times bars.
        static let labelColumn: CGFloat = 92
        static let valueColumn: CGFloat = 48
        /// A small marker dot, like the route's start point.
        static let dot: CGFloat = 16
        /// Meter heights.
        static let meter: CGFloat = 8
        static let meterThin: CGFloat = 4
        /// Tint swatches in the avatar picker.
        static let swatch: CGFloat = 36
        /// The +/− buttons of a value stepper and the live workout controls.
        static let stepperButton: CGFloat = 52
        static let liveControl: CGFloat = 76
        /// Tall choice rows in onboarding, and body-field rows.
        static let choiceRow: CGFloat = 60
        static let fieldRow: CGFloat = 52
        /// An inline wheel picker under a body or date row.
        static let wheel: CGFloat = 180
        /// One half of a kg | lb unit pill.
        static let unitPill: CGFloat = 34
        static let unitPillHeight: CGFloat = 26
        static let banner: CGFloat = 36
        static let avatarLarge: CGFloat = 112
        /// Mascot sizes beyond hero and small.
        static let mascotLarge: CGFloat = 180
        static let mascotMedium: CGFloat = 140
        static let mascotList: CGFloat = 120
        static let mascotTiny: CGFloat = 64
        static let mascotPromise: CGFloat = 72
        /// Award badge in its detail sheet, and a badge tile in the Recent row.
        static let badgeLarge: CGFloat = 120
        static let badgeTile: CGFloat = 92
        /// Chart and map heights beyond the main chart.
        static let chartCompact: CGFloat = 120
        static let chartMedium: CGFloat = 160
        /// The narrowest a Today metric tile gets, so short values still read as tiles.
        static let chipMin: CGFloat = 96
        /// A week-strip bar never drops below this, so a quiet day still shows.
        static let barFloor: CGFloat = 6
        static let weekStrip: CGFloat = 88
        static let map: CGFloat = 240
        static let liveMap: CGFloat = 220
        static let paywallHero: CGFloat = 300
        static let planCard: CGFloat = 110
        /// The suggested-goal row in onboarding.
        static let goalRow: CGFloat = 76
        /// The line sample in a chart legend.
        static let legendKey: CGFloat = 16
        /// The System / Light / Dark circles in Settings.
        static let appearanceSwatch: CGFloat = 40
        /// Where the "Tap Allow" hint sits from the screen center: under the Allow button of a system alert.
        static let allowHintOffset = CGSize(width: 72, height: 268)
        /// The check badge on the corner of a selected plan.
        static let planBadge: CGFloat = 26
        static let weightSparkline = CGSize(width: 120, height: 44)
        /// The symbol on a challenge's hexagon.
        static let challengeGlyph: CGFloat = 36
    }

    /// Text sizes past which a fixed-size graphic stops growing its labels: chart axes and the week
    /// strip keep their bars readable, the ring keeps its number inside the circle.
    enum TypeCap {
        static let chart = DynamicTypeSize.xxxLarge
        static let ring = DynamicTypeSize.accessibility1
        /// A symbol inside a fixed-size circle (the + button, steppers, live controls) stays inside it.
        static let glyph = DynamicTypeSize.xxxLarge
    }

    enum Typeface {
        static let hero = Font.system(size: 56, weight: .bold, design: .rounded)
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .bold)
        /// The paywall headline: big, but one line on a phone at the default size.
        static let paywallTitle = Font.system(.title, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption, design: .rounded, weight: .semibold)
        static let number = Font.system(.title3, design: .rounded, weight: .bold)
        /// The 3-2-1 countdown and the live workout clock.
        static let countdown = Font.system(size: 140, weight: .bold, design: .rounded)
        static let clock = Font.system(size: 64, weight: .bold, design: .rounded)
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    nonisolated convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
