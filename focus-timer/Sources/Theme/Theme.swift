import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Light and dark are designed
/// together: a kitchen timer on a cream desk by day, the same timer under a warm lamp at night.
enum Theme {
    /// Burnt orange: the wedge, the primary action, today. Spent on one thing per screen.
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1A120C)
    /// Breaks and finished sessions.
    static let breakTone = Color(light: 0x2E7D6B, dark: 0x5BAF9A)
    static let onBreak = Color(light: 0xFFFFFF, dark: 0x0C1814)

    /// Paper: every screen.
    static let background = Color(light: 0xFAF6F1, dark: 0x17120E)
    /// The screen while a session runs: deeper, so the dial is all that is left.
    static let deep = Color(light: 0xF1E6D8, dark: 0x0E0A07)
    /// Raised objects: the dial face, its cap, the label field, settings rows.
    static let raised = Color(light: 0xFFFDF9, dark: 0x211A15)
    static let ink = Color(light: 0x1D1712, dark: 0xF4EDE5)
    static let secondary = Color(light: 0x7A6E64, dark: 0xA99B8E)
    /// Minor ticks and other marks that carry no text.
    static let muted = Color(light: 0xB3A79C, dark: 0x5E534A)
    /// Rules and outlines. A touch heavier at night so they still read on near-black.
    static let hairline = Color(light: 0x1D1712, lightOpacity: 0.1, dark: 0xF4EDE5, darkOpacity: 0.16)
    /// Bars of past days in the week chart.
    static let chartBar = Color(light: 0x1D1712, lightOpacity: 0.16, dark: 0xF4EDE5, darkOpacity: 0.22)
    static let destructive = Color(light: 0xB3261E, dark: 0xE2645B)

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

    /// Depth. One object casts a shadow, the dial's cap: neutral, short and tight, so it reads as a
    /// knob. On dark the cap's hairline carries the edge and the shadow only deepens it.
    enum Elevation {
        static let capShadow = Color(light: 0x1D1712, lightOpacity: 0.12, dark: 0x000000, darkOpacity: 0.3)
        static let capRadius: CGFloat = 3
        static let capY: CGFloat = 1.5
    }

    enum Opacity {
        /// A paused countdown.
        static let dimmed = 0.45
        static let disabled = 0.4
        /// Outlines that must read stronger than a hairline: a focused field, an empty radio.
        static let outline = 0.3
        /// Ticks for days still to come in the trial timeline.
        static let futureTick = 0.35
        /// Dashed outlines of sessions still to come today.
        static let slot = 0.45
    }

    /// How a pressed control answers: a little smaller and dimmer, never bigger.
    enum Press {
        static let scale = 0.98
        static let opacity = 0.85
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
    }

    enum Radius {
        /// Buttons and the label field.
        static let control: CGFloat = 16
        /// Option rows in onboarding.
        static let row: CGFloat = 14
        /// The plan card in Settings, the one raised object there: control radius plus its inset.
        static let card: CGFloat = 20
        /// Each session block in the week chart.
        static let block: CGFloat = 4
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The row under the primary button: Restore, Terms, Privacy on the paywall, empty in
        /// onboarding, so both buttons sit at the same height on screen.
        static let linksRow: CGFloat = 44
        /// Each link in that row: wide enough that the three read as separate targets 8 pt apart.
        static let linkWidth: CGFloat = 88
        static let field: CGFloat = 52
        static let chip: CGFloat = 36
        /// Smallest tap target.
        static let hit: CGFloat = 44
        static let radio: CGFloat = 22
        /// The Focus dial on large phones; it shrinks to fit smaller ones.
        static let dialMax: CGFloat = 340
        /// The Focus dial when the screen scrolls at accessibility text sizes.
        static let dialScrolling: CGFloat = 240
        static let onboardingDial: CGFloat = 196
        /// Most of the screen height the onboarding dial may take.
        static let onboardingDialShare = 0.24
        static let paywallDial: CGFloat = 168
        /// The wedge glyph that leads each session row and length option.
        static let miniDial: CGFloat = 28
        static let goalDot: CGFloat = 10
        static let goalDotLarge: CGFloat = 12
        /// Gap between goal dots, as a fraction of a dot.
        static let goalDotGap = 0.8
        /// The daily-goal glyph in onboarding: two rows of four small dots.
        static let goalGlyphDot: CGFloat = 5
        static let goalGlyphPerRow = 4
        static let progressTick = CGSize(width: 3, height: 14)
        static let weekChart: CGFloat = 168
        /// Each day's stack of blocks as a share of its slot.
        static let weekBarWidth = 0.5
        /// Paper left between two session blocks stacked on one day.
        static let blockGap: CGFloat = 2
        /// A block never draws thinner than this, so a short session still shows.
        static let blockMin: CGFloat = 3
        /// The daily goal's dashed line in the week chart, and its legend glyph.
        static let goalDash: [CGFloat] = [4, 3]
        static let goalLegend = CGSize(width: 16, height: 1)
        /// Today's session slots on the Focus screen: one small dial per planned session.
        static let slot: CGFloat = 16
        static let slotGap: CGFloat = 6
        /// Most slots shown in one row; past that the rest are counted in text.
        static let slotsMax = 12
        /// A session row's leading glyph and the dashed slot that invites the next session.
        static let rowGlyph: CGFloat = 28
        /// The bar under a day in History, filling toward the daily goal.
        static let goalBar: CGFloat = 4
        /// Settings and History rows.
        static let row: CGFloat = 52
        /// Leading icon column in Settings rows, so every title starts on one line.
        static let rowIcon: CGFloat = 24
        /// The value between minus and plus in the plan card, wide enough for "60 min".
        static let stepValue: CGFloat = 56
        /// The read-only dial in the Settings plan card.
        static let planDial: CGFloat = 112
        /// Room the idle controls need (field, chip strip at tap height, button and the gaps between), kept while a
        /// session runs so the dial never jumps between states.
        static let controls: CGFloat = field + hit + primaryButton + Spacing.md * 2
    }

    /// Proportions of the dial, as fractions of its diameter, so every size reads the same.
    enum Dial {
        static let rimInset = 0.02
        static let tickBand = 0.1
        static let majorTick = 0.055
        static let minorTick = 0.03
        static let majorTickWidth = 0.0085
        static let minorTickWidth = 0.005
        /// The cap in the middle, as a fraction of the wedge radius.
        static let cap = 0.66
        static let knob = 0.044
        static let knobStroke = 0.013
        static let faceStroke = 1.0
        /// The square the cap's reading may fill, as a fraction of the cap.
        static let capContent = 0.7
        /// Inset of the wedge inside a mini dial's ring.
        static let miniInset = 0.12
        static let minKnobStroke: CGFloat = 2
        /// Radius around the centre where turning is ignored, as a fraction of the diameter.
        static let deadZone = 0.08
        /// Minutes in one full turn, like a kitchen timer.
        static let maxMinutes = 60
        /// The Focus dial prints its minutes on the rim, every fifth minute, like a real timer.
        /// To make room the ticks there are shorter; the face keeps its size. The numerals sit at
        /// this distance from the centre, clear of the face and of the 15 and 45 ticks.
        static let numeralEvery = 5
        static let numeralSize = 0.03
        static let numeralMinSize: CGFloat = 9
        static let numeralRadius = 0.414
        static let numeralMajorTick = 0.026
        static let numeralMinorTick = 0.014
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, weight: .semibold)
        static let title = Font.system(.title2, weight: .semibold)
        static let headline = Font.headline
        static let body = Font.body
        static let subheadline = Font.subheadline
        static let caption = Font.footnote

        /// Unbounded, for numbers that mean something. Large sizes are scaled down to fit the
        /// space they sit in (the dial's cap), so they start big.
        static let numeralHero = Font.custom(FontName.semibold, size: 80, relativeTo: .largeTitle)
        static let numeralLarge = Font.custom(FontName.semibold, size: 44, relativeTo: .largeTitle)
        static let numeral = Font.custom(FontName.medium, size: 26, relativeTo: .title)
        static let numeralRow = Font.custom(FontName.medium, size: 20, relativeTo: .title3)
        /// Screen titles (History, Settings): Unbounded at display size, the timer's own face.
        static let screenTitle = Font.custom(FontName.medium, size: 34, relativeTo: .largeTitle)
        static let titleTracking: CGFloat = -0.5
        static let titleFit = 0.7
        /// How far numbers may shrink to stay on one line: the dial's cap reading starts very large
        /// and is meant to shrink a lot; figures and short captions only a little.
        static let capFit = 0.2
        static let figureFit = 0.6
        static let captionFit = 0.7
        static let savedFit = 0.5
        /// How far a one-line button label may shrink before the largest text sizes clip it.
        static let buttonScale = 0.7
        /// The paywall's small links stay on one row at every size, shrinking this far at most.
        static let linkScale = 0.5
        /// Tight tracking for the large numerals only.
        static let numeralTracking: CGFloat = -1.5
    }

    enum FontName {
        static let medium = "Unbounded-Medium"
        static let semibold = "Unbounded-SemiBold"
    }
}
