import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. The gym floor: steel-grey
/// surfaces that step up in lightness instead of casting shadows, chalk amber for the one thing that
/// matters on a screen, and a red kept for personal records. Dark is designed first; light is
/// concrete with the amber darkened so it reads as text.
enum Theme {
    /// Chalk amber, set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Everything amber reads this.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and marks on an amber fill: near-black in both modes (white on amber is under 4.5:1).
    static let onAccent = Color(light: 0x0F1012, dark: 0x0F1012)
    static let background = Color(light: 0xF1F1EF, dark: 0x0F1012)
    /// Tables and panels.
    static let surface = Color(light: 0xFFFFFF, dark: 0x1A1C20)
    /// Stepper fields, chips and tracks: one step above the surface.
    static let raised = Color(light: 0xE8E8E4, dark: 0x25282E)
    /// Hairline grid between rows and around tables.
    static let hairline = Color(light: 0xDCDCD7, dark: 0x2C2F36)
    static let ink = Color(light: 0x0F1012, dark: 0xF2F2F0)
    static let muted = Color(light: 0x66696F, dark: 0x8E9096)
    /// Personal records only: the PR badge, record weights.
    static let record = Color(light: 0xD13438, dark: 0xE5484D)
    /// White on the light red, near-black on the brighter dark red: both above 4.5:1.
    static let onRecord = Color(light: 0xFFFFFF, dark: 0x0F1012)
    static let danger = Color(light: 0xD13438, dark: 0xE5484D)
    /// A checked set's row, a selected chip or plan: amber at low strength.
    static let accentTint = accent.opacity(Opacity.tint)
    /// Past weeks on the volume chart.
    static let chartQuiet = Color(light: 0xC9C9C3, dark: 0x3A3D44)
    /// A planned set block not done yet, the trend line and dashed add rows: steel that still reads on a table.
    static let blockQuiet = Color(light: 0xB4B4AE, dark: 0x4A4D55)
    /// The track under a meter: one step above the table.
    static let track = Color(light: 0xE8E8E4, dark: 0x2A2D33)

    enum Spacing {
        /// Vertical padding inside the small badges (PR, Save 77%) and between a title and its detail line.
        static let hair: CGFloat = 2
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
        /// Tables, panels, fields and buttons: the one corner of the gym floor.
        static let table: CGFloat = 8
        /// Badges and the check inside a cell.
        static let small: CGFloat = 4
        /// A set block's corner, at most half its width.
        static let block: CGFloat = 1.5
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The fixed row under the primary button (paywall links; empty on onboarding).
        static let linksRow: CGFloat = 44
        static let tapTarget: CGFloat = 44
        /// A table row's minimum height.
        static let row: CGFloat = 52
        /// The set-number column; the PR badge takes the same slot.
        static let setColumn: CGFloat = 40
        /// The check cell: a full 44 pt target.
        static let checkColumn: CGFloat = 44
        /// − and + inside a stepper: 28 × 44 so a weight like 102.5 fits on a 375 pt phone.
        static let stepButton: CGFloat = 28
        static let fieldHeight: CGFloat = 44
        /// Points of sideways drag per step when scrubbing a field.
        static let scrubStep: CGFloat = 14
        static let weekRing: CGFloat = 248
        static let weekRingStroke: CGFloat = 16
        static let todayDot: CGFloat = 6
        static let progressCell: CGFloat = 24
        static let drainBar: CGFloat = 8
        /// The grabber at the top of the rest panel.
        static let xxsBar: CGFloat = 4
        static let restPanelMaxWidth: CGFloat = 560
        static let chart: CGFloat = 176
        static let emptyMark: CGFloat = 88
        static let iconCell: CGFloat = 28
        /// A meter toward a goal (the week board) and the goal ticks in Settings.
        static let meter: CGFloat = 6
        /// Set blocks under a routine or session row: one block per set.
        static let blockHeight: CGFloat = 10
        static let blockWidth: CGFloat = 6
        static let blockGap: CGFloat = 2
        /// Space between one exercise's blocks and the next.
        static let blockGroupGap: CGFloat = 6
        /// The top-set trend beside a record.
        static let sparkWidth: CGFloat = 56
        static let sparkHeight: CGFloat = 24
        static let sparkDot: CGFloat = 5
        /// The trend draws at most this many sessions.
        static let sparkSessions = 8
        static let swatch: CGFloat = 12
        /// The onboarding plan table: compact rows and a fixed label column.
        static let planRow: CGFloat = 40
        static let planLabel: CGFloat = 64
        static let chip: CGFloat = 64
        /// Swipe the rest panel down this far to dismiss it.
        static let panelDismiss: CGFloat = 60
        /// The editor's sets stepper takes this share of the row.
        static let setsStepperShare: CGFloat = 0.4
        /// Bar width as a share of each week's slot on the volume chart.
        static let barShare: CGFloat = 0.56
        /// Point sizes on the top-set line: the latest session and the rest.
        static let chartPointLatest: CGFloat = 90
        static let chartPoint: CGFloat = 30
    }

    enum Opacity {
        static let pressed: Double = 0.7
        static let disabled: Double = 0.4
        /// A checked set's numbers sit back a little.
        static let done: Double = 0.6
        /// Amber at low strength under a checked row, a selected chip or plan.
        static let tint: Double = 0.18
    }

    /// How far a one-line number or label may shrink before it would wrap or clip.
    enum Fit {
        /// Hero numbers and stat values.
        static let number: CGFloat = 0.5
        /// The number inside a set-table field.
        static let field: CGFloat = 0.6
        /// Column labels and the paywall links row.
        static let label: CGFloat = 0.7
        /// Button titles.
        static let button: CGFloat = 0.75
        /// Chip titles and plan-table values.
        static let chip: CGFloat = 0.8
    }

    enum Line {
        static let hairline: CGFloat = 1
        static let chart: CGFloat = 2.5
        static let dash: [CGFloat] = [4, 4]
        /// The top-set trend's line.
        static let spark: CGFloat = 1.5
    }

    /// SF Symbol weights, on text styles so the glyphs scale with Dynamic Type next to their labels.
    enum Icon {
        /// Disclosure chevrons at the end of a row.
        static let chevron = Font.footnote.weight(.semibold)
        /// Small glyphs inside a cell: play, remove, the plan check.
        static let cell = Font.footnote.weight(.bold)
        /// The − and + of a stepper and the plan-table check.
        static let step = Font.caption.weight(.bold)
        /// The set check, the one glyph that should read from arm's length.
        static let check = Font.body.weight(.bold)
        /// Back, options and other bar glyphs.
        static let bar = Font.body.weight(.semibold)
        /// Leading glyphs of settings and benefit rows.
        static let row = Font.body
        /// The add button beside a screen title and the picker's check boxes.
        static let large = Font.title3.weight(.semibold)
        static let box = Font.title3
    }

    enum Typeface {
        private static let condensedBold = "BarlowCondensed-Bold"
        private static let condensedSemibold = "BarlowCondensed-SemiBold"
        private static let regular = "Barlow-Regular"
        private static let medium = "Barlow-Medium"
        private static let semibold = "Barlow-SemiBold"

        /// Scoreboard numbers: the week count, the rest clock, volume, the heaviest set.
        static let numeral = Font.custom(condensedBold, size: 84, relativeTo: .largeTitle).monospacedDigit()
        /// Second-level numbers: workout header stats, paywall scoreboard cells.
        static let numeralMedium = Font.custom(condensedBold, size: 40, relativeTo: .title).monospacedDigit()
        /// Numbers in rows: set numbers, prices, row values.
        static let numeralSmall = Font.custom(condensedSemibold, size: 24, relativeTo: .title3).monospacedDigit()
        /// The number inside a set-table field.
        static let stepper = Font.custom(condensedBold, size: 22, relativeTo: .title3).monospacedDigit()
        /// The four tab screens' titles: the gym floor's scoreboard face at full size.
        static let masthead = Font.custom(condensedBold, size: 48, relativeTo: .largeTitle)
        /// Pushed screens' titles (long exercise names wrap here).
        static let display = Font.custom(condensedBold, size: 36, relativeTo: .largeTitle)
        /// Onboarding, paywall and editor titles.
        static let title = Font.custom(condensedBold, size: 32, relativeTo: .title)
        /// Exercise and routine names, chip labels.
        static let heading = Font.custom(condensedSemibold, size: 22, relativeTo: .title3)
        static let button = Font.custom(condensedBold, size: 21, relativeTo: .headline)
        static let body = Font.custom(regular, size: 17, relativeTo: .body)
        static let label = Font.custom(semibold, size: 15, relativeTo: .subheadline)
        static let caption = Font.custom(medium, size: 13, relativeTo: .footnote)
        /// Column labels of a table and section headers.
        static let column = Font.custom(semibold, size: 13, relativeTo: .footnote)
        /// The PR badge.
        static let badge = Font.custom(condensedBold, size: 14, relativeTo: .caption)
        /// Chart axis labels.
        static let axis = Font.custom(medium, size: 12, relativeTo: .caption)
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
