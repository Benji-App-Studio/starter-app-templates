import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Light and dark are designed
/// together: a glass of water on a sunny windowsill by day, the same glass by a dark window at night.
enum Theme {
    /// Deep water: the front wave, toggles and the selected tab. Used rarely in the chrome.
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The accent for small text on the page (Undo, a saving): darkened towards ink in light mode and
    /// lifted towards white in dark mode, so the default accent keeps 4.5:1 on the page.
    static let accentInk = Color(
        light: HexColor.mix(AppConfig.accentLight, towards: Palette.inkLight, by: 0.3),
        dark: HexColor.mix(AppConfig.accentDark, towards: 0xFFFFFF, by: 0.2)
    )
    /// Light water: the back wave and the bars of days that missed the goal.
    static let water = Color(light: 0x7FD3F5, dark: 0x5CC2E8)

    /// The page every screen sits on.
    static let background = Color(light: Palette.pageLight, dark: Palette.pageDark)
    /// The few raised things: settings rows, the amount sheet, the accessory's buttons.
    static let surface = Color(light: 0xFFFFFF, dark: 0x11283A)
    static let ink = Color(light: Palette.inkLight, dark: Palette.inkDark)
    static let secondary = Color(light: 0x587487, dark: 0x8FA9BA)
    /// Marks that carry no text: empty radios, chart tracks, the glass's quarter ticks.
    static let muted = Color(light: 0xA9BECC, dark: 0x41596B)
    /// Ink blended into the page: solid, so a hairline reads the same on the page and on a sheet,
    /// and a little stronger in dark mode, where thin lines fade first.
    static let hairline = Color(
        light: HexColor.mix(Palette.pageLight, towards: Palette.inkLight, by: 0.12),
        dark: HexColor.mix(Palette.pageDark, towards: Palette.inkDark, by: 0.16)
    )

    /// The primary button is ink, so the blue stays with the water.
    static let button = Color(light: Palette.inkLight, dark: Palette.inkDark)
    static let onButton = Color(light: 0xFFFFFF, dark: 0x0A1A26)
    static let destructive = Color(light: 0xB83A2E, dark: 0xE57B70)

    /// The page and ink values the blended colours above are worked out from.
    enum Palette {
        static let pageLight: UInt32 = 0xEEF6FB
        static let pageDark: UInt32 = 0x0A1A26
        static let inkLight: UInt32 = 0x0F2A3D
        static let inkDark: UInt32 = 0xE6F1F8
    }

    /// The glass itself: its clear inside, its rim and the light on its left wall.
    enum Glass {
        static let inside = Color(light: 0xF8FCFE, dark: 0x0F2433)
        static let edge = Color(light: 0xB4CCDB, dark: 0x4E6B80)
        static let highlight = Color(light: 0xFFFFFF, dark: 0x9CC4DC).opacity(0.55)
        /// The soft contact shadow where the glass stands on the sill.
        static let sill = Color(light: 0x0F2A3D, dark: 0x000000).opacity(0.08)
        static let backWaveOpacity = 0.6
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        /// Buttons, the amount field, the accessory's cups.
        static let control: CGFloat = 16
        /// Bars in the week chart.
        static let bar: CGFloat = 6
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
        /// The week chart's goal line.
        static let goalDash: [CGFloat] = [4, 5]
    }

    enum Opacity {
        static let disabled = 0.4
        /// A pressed button dims to this.
        static let pressed = 0.85
    }

    /// How far a line of text may shrink before it would clip (`minimumScaleFactor`), and the press
    /// scale. Large numerals shrink more than short labels.
    enum Scale {
        static let hero = 0.6
        static let line = 0.7
        static let figure = 0.8
        static let pressed = 0.98
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The row under the primary button: Restore, Terms, Privacy on the paywall, empty in
        /// onboarding, so both buttons sit at the same height on screen.
        static let linksRow: CGFloat = 44
        /// Smallest tap target.
        static let hit: CGFloat = 44
        static let row: CGFloat = 56
        /// Glass widths; each glass is `Glass.aspect` times as tall.
        static let todayGlass: CGFloat = 176
        static let onboardingGlass: CGFloat = 64
        static let paywallGlass: CGFloat = 120
        static let emptyGlass: CGFloat = 64
        /// The app mark in the example reminder.
        static let reminderGlass: CGFloat = 32
        /// The cup glyph in the accessory and in log rows; taller cups are drawn taller.
        static let cupGlyph: CGFloat = 24
        static let cupButtonWidth: CGFloat = 64
        static let stepper: CGFloat = 48
        static let dayTrack = CGSize(width: 72, height: 8)
        static let weekChart: CGFloat = 176
        /// Bar width as a share of each day's slot in the week chart.
        static let barRatio = 0.56
        static let symbolColumn: CGFloat = 24
    }

    /// How full the still glasses in empty states and the example reminder are drawn.
    enum Fill {
        static let history = 0.3
        static let reminder = 0.6
    }

    /// Proportions of the drawn glass, as fractions of its width or height.
    enum GlassShape {
        static let aspect: CGFloat = 1.3
        static let rimLeft = 0.1
        static let rimRight = 0.9
        static let baseLeft = 0.21
        static let baseRight = 0.79
        static let rimY = 0.04
        static let baseY = 0.95
        static let corner = 0.1
        /// Gap between the glass wall and the water, as a fraction of the width.
        static let wall = 0.03
        static let edgeWidth = 0.018
        static let markWidth = 0.012
        static let markLong = 0.1
        static let markShort = 0.06
        static let sillHeight = 0.05
        /// How far the sill shadow reaches past the base on each side.
        static let sillSpread = 0.06
        /// The band of light on the left wall: its inset from the wall and its width.
        static let highlightInset = 0.02
        static let highlightWidth = 0.02
        /// The band starts this many insets in from the rim corner (across, down) and ends this many
        /// in from the base, stopping short of the base corner by this share of the corner.
        static let highlightTop = (across: 3.0, down: 4.0)
        static let highlightBottomAcross = 2.0
        static let highlightBottomCorner = 1.1
        /// A full glass stops this many wall widths under the rim; marks sit this many in from the wall.
        static let fullBelowRim = 3.0
        static let markInset = 2.0
        /// How far the side walls flare past the base corner, as a share of the corner.
        static let cornerFlare = 0.1
        /// Thinnest the rim and the marks are drawn, in points, on small glasses.
        static let minLine: CGFloat = 1.5
    }

    /// Proportions of the small cup glyph, as fractions of its box.
    enum CupShape {
        static let rimLeft = 0.22
        static let rimRight = 0.78
        static let baseLeft = 0.3
        static let baseRight = 0.7
        /// The smallest cup is this tall; the largest adds `extraHeight`.
        static let minHeight = 0.5
        static let extraHeight = 0.45
        /// Where the water starts, as a share of the cup's height from the rim.
        static let emptyShare = 0.38
        static let lineWidth: CGFloat = 1.75
    }

    /// The water surface: two slow sine layers.
    enum Wave {
        /// Height of the drifting surface, as a fraction of the glass width.
        static let ambient = 0.014
        /// Extra height a pour adds at its peak.
        static let kick = 0.05
        /// Crests across the glass.
        static let frequency = 1.3
        /// Seconds for one lap of the front and back layers.
        static let frontPeriod = 3.4
        static let backPeriod = 4.8
        /// How far the back layer sits above the front, as a fraction of the width.
        static let backLift = 0.02
        /// The back layer is a little lower and runs half a crest behind the front.
        static let backScale = 0.8
        static let backOffset = Double.pi * 0.6
        /// The pour's swell: rises over `rise` seconds, then fades with this time constant.
        static let rise = 0.25
        static let decay = 0.7
        static let segments = 36
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded, weight: .semibold)
        static let title = Font.system(.title2, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let callout = Font.system(.callout, design: .rounded)
        static let subheadline = Font.system(.subheadline, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)

        /// Semibold rounded numerals. The hero is today's total and the plan's goal.
        static let numeralHero = Font.system(.largeTitle, design: .rounded, weight: .semibold).scaled(by: 1.8)
        static let numeralLarge = Font.system(.largeTitle, design: .rounded, weight: .semibold)
        static let numeral = Font.system(.title2, design: .rounded, weight: .semibold)
        static let numeralRow = Font.system(.body, design: .rounded, weight: .semibold)
    }
}
