import SwiftUI

/// The only place colors, spacing, radii and type are defined. Clean air and a trail with milestone
/// markers: green-tinted neutrals, one trail green, milestone gold used only for what is next.
enum Theme {
    // MARK: Palette (light, dark)

    static let background = Color(light: 0xF4F7F5, dark: 0x0E1714)
    /// Raised panels and rows.
    static let surface = Color(light: 0xFFFFFF, dark: 0x16221E)
    /// Wells and tracks: the ring's track, the trail line, stepper wells.
    static let sunken = Color(light: 0xE6EDE9, dark: 0x22312B)
    static let ink = Color(light: Palette.inkLight, dark: 0xEAF2EE)
    static let secondary = Color(light: 0x5D6F67, dark: 0xA0B1A9)
    static let muted = Color(light: 0x74857D, dark: 0x7D8E86)
    /// A little stronger in dark mode, where thin lines fade first.
    static let hairline = Color(light: 0x12251D, dark: 0xEAF2EE, lightOpacity: 0.09, darkOpacity: 0.14)

    /// Trail green: the ring's arc, the trail's fill, the primary button, selection.
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The accent as small text on the page ("Now", a reached date, "Active"): darkened towards ink in
    /// light mode so it keeps 4.5:1 on the background; the dark accent already does.
    static let accentInk = Color(light: HexColor.mix(AppConfig.accentLight, towards: Palette.inkLight, by: 0.3), dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x08170F)
    static let accentWash = accent.opacity(0.1)
    /// Milestone gold: the next marker only.
    static let gold = Color(light: 0xC9922E, dark: 0xD9A94F)
    /// Gold dark enough to read as text on the light background.
    static let goldInk = Color(light: 0x8F6413, dark: 0xD9A94F)
    static let goldWash = gold.opacity(0.16)
    /// The hold-to-reset button and destructive rows only.
    static let danger = Color(light: 0xB5483A, dark: 0xE07A66)
    static let dangerWash = danger.opacity(0.12)
    /// The hold-to-reset fill.
    static let dangerFill = danger.opacity(0.22)
    /// An empty radio or check circle.
    static let unselected = muted.opacity(0.5)
    /// Chart bars for days other than today.
    static let chartRest = muted.opacity(0.55)
    /// Runs that ended: still time free, so still green, but quieter than the run going now.
    static let pastRun = accent.opacity(0.45)

    /// The two-layer elevation of the counter panel and the craving card: a tight contact shadow
    /// and a soft ambient one, both neutral.
    static let shadowContact = Color(light: 0x0B1712, dark: 0x000000, lightOpacity: 0.08, darkOpacity: 0.5)
    static let shadowAmbient = Color(light: 0x0B1712, dark: 0x000000, lightOpacity: 0.07, darkOpacity: 0.35)

    /// Hex values other colours are worked out from.
    enum Palette {
        static let inkLight: UInt32 = 0x12251D
    }

    /// The two layers of `Elevation`.
    enum Shadow {
        static let contactRadius: CGFloat = 1
        static let contactY: CGFloat = 1
        static let ambientRadius: CGFloat = 24
        static let ambientY: CGFloat = 12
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
        static let gutter: CGFloat = lg
        /// Inside the counter panel.
        static let panel: CGFloat = lg
        /// Inside the craving card, so its button nests at `Radius.control`.
        static let card: CGFloat = 16
    }

    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
        /// Trail nodes and the ring's milestone marker.
        static let node: CGFloat = 3
        /// The line between onboarding's progress markers.
        static let progress: CGFloat = 2
    }

    /// Letter spacing, only ever tightened on large display type.
    enum Tracking {
        static let masthead: CGFloat = -0.6
    }

    enum Fade {
        static let disabled = 0.4
        static let busy = 0.5
        static let pressed = 0.85
    }

    /// Scale factors: the press response, and how far text may shrink before it truncates.
    enum Scale {
        static let pressed = 0.98
        /// The counter's hero number and the History total.
        static let hero = 0.5
        /// Figures in a row and the onboarding preview's days.
        static let figure = 0.6
        /// A run's duration on the slip sheet.
        static let title = 0.7
        /// Button titles, short labels and dates.
        static let label = 0.8
    }

    /// The breathing circle at rest, between breaths.
    enum Breath {
        /// The disc's size after the out-breath, as a share of the full circle.
        static let restingScale = 0.58
        /// The halo's opacity while the disc is small.
        static let haloRest = 0.4
    }

    enum Radius {
        /// Buttons, option rows, plan rows, fields.
        static let control: CGFloat = 12
        /// The two elevated surfaces, the onboarding preview and sheets.
        static let card: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        /// The compact links row under the primary button (reserved and empty on onboarding).
        static let linksRow: CGFloat = 44
        static let optionRow: CGFloat = 64
        static let ringStroke: CGFloat = 12
        static let trailLine: CGFloat = 4
        static let trailNode: CGFloat = 16
        static let trailNextNode: CGFloat = 22
        static let trailRail: CGFloat = 28
        static let trailRow: CGFloat = 76
        static let symbol: CGFloat = 24
        static let dot: CGFloat = 10
        /// The next-milestone bar.
        static let meter: CGFloat = 6
        /// The round drawn object on the craving done step.
        static let emblem: CGFloat = 96
        static let chart: CGFloat = 150
        /// How far the cravings chart's scale reaches past its peak, so the peak's count fits inside.
        static let chartHeadroom: Double = 1.3
        static let chartBar: CGFloat = 20
        /// The counter ring and breathing circle never grow past this on large phones.
        static let heroMax: CGFloat = 300
        static let previewRing: CGFloat = 64
        /// The route of all ten markers inside the counter panel.
        static let routeNode: CGFloat = 10
        static let routeNextNode: CGFloat = 14
        static let routeStart: CGFloat = 8
        /// The History strip of every run on the calendar.
        static let timeline: CGFloat = 14
        /// The gap cut between two runs on that strip, where a slip ended one.
        static let timelineCut: CGFloat = 4
        /// The round well behind a Settings symbol.
        static let settingsWell: CGFloat = 32
        static let settingsRow: CGFloat = 56
        /// The thin bars on attempt rows and trigger rows.
        static let thinBar: CGFloat = 4
    }

    enum Typeface {
        private static let bold = "Manrope-Bold"
        private static let medium = "Manrope-Medium"

        /// The counter's days or hours.
        static let numeral = Font.custom(bold, size: 84, relativeTo: .largeTitle)
        /// hh:mm:ss under the counter, the breathing countdown.
        static let numeralSmall = Font.custom(bold, size: 26, relativeTo: .title2)
        /// The onboarding preview's days and the big counts on Milestones.
        static let previewNumeral = Font.custom(bold, size: 56, relativeTo: .largeTitle)
        /// Screen titles, set in the app's own face instead of the system navigation title.
        static let masthead = Font.custom(bold, size: 36, relativeTo: .largeTitle)
        /// Settings group headings and sub-headings inside a section.
        static let heading = Font.custom(bold, size: 18, relativeTo: .headline)
        static let display = Font.custom(bold, size: 32, relativeTo: .largeTitle)
        static let title = Font.custom(bold, size: 24, relativeTo: .title2)
        /// Stat values and prices.
        static let figure = Font.custom(bold, size: 20, relativeTo: .title3)
        static let button = Font.custom(bold, size: 17, relativeTo: .headline)
        /// Labels and row titles.
        static let label = Font.custom(medium, size: 16, relativeTo: .callout)
        static let labelStrong = Font.custom(bold, size: 16, relativeTo: .callout)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let emblem = Font.system(.largeTitle)
    }
}
