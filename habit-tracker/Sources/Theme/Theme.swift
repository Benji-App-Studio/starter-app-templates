import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Light and dark are designed
/// together: dark lifts the surfaces above the background and lightens the violet, and text on the
/// accent flips to ink there because white on the lighter violet is under 4.5:1.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Every accent tint below derives from it.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x14122A)
    static let background = Color(light: 0xF7F6FB, dark: 0x121120)
    /// Habit keys, cards and settings groups.
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1A2E)
    /// Fields and empty sockets: a step below the surface.
    static let sunken = Color(light: 0xEFEDF7, dark: 0x181629)
    /// Empty ring segments, missed days on the year grid and empty dots.
    static let track = Color(light: 0xE4E1F0, dark: 0x2E2B48)
    static let ink = Color(light: 0x17152B, dark: 0xF2F0FA)
    static let secondary = Color(light: 0x6E6A86, dark: 0xA9A5C2)
    static let muted = Color(light: 0x8F8BA6, dark: 0x7C7898)
    /// Key edges and dividers. Stronger in dark so the edge still reads on the lifted surface.
    static let hairline = Color(light: 0x17152B, dark: 0xF2F0FA, lightOpacity: 0.08, darkOpacity: 0.14)
    /// Streak marks only: the flame and today's outline on the year grid.
    static let streak = Color(light: 0xE59A2F, dark: 0xF0B45A)
    static let streakSoft = Color(light: 0xE59A2F, dark: 0xF0B45A).opacity(0.16)
    static let danger = Color(light: 0xC2412D, dark: 0xFF7A66)
    /// Secondary text on the accent (done keys, the selected answer or plan).
    static let onAccentSecondary = Color(light: 0xFFFFFF, dark: 0x14122A).opacity(0.82)
    /// The hold ring's socket and track on a done key.
    static let onAccentSocket = Color(light: 0xFFFFFF, dark: 0x14122A).opacity(0.16)
    static let onAccentTrack = Color(light: 0xFFFFFF, dark: 0x14122A).opacity(0.3)
    /// Past weeks on the week chart.
    static let accentQuiet = accent.opacity(0.4)
    /// A selected chip's fill.
    static let accentTint = accent.opacity(0.12)
    /// The short, tight shadow that sets a key into the board.
    static let keyShadow = Color(light: 0x17152B, dark: 0x000000).opacity(0.14)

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
        /// Habit keys and cards: chunky, continuous corners.
        static let card: CGFloat = 22
        /// Buttons and fields.
        static let control: CGFloat = 16
        /// Small chips and icon sockets.
        static let small: CGFloat = 10
        /// The week chart's bars.
        static let bar: CGFloat = 5
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The fixed row under the primary button (paywall links; empty on onboarding).
        static let linksRow: CGFloat = 44
        static let tapTarget: CGFloat = 44
        /// A round socket in the symbol picker: a tap target with a little room around the glyph.
        static let symbolKey: CGFloat = 48
        static let keyMinHeight: CGFloat = 156
        static let holdRing: CGFloat = 52
        static let holdRingLarge: CGFloat = 60
        static let ringStroke: CGFloat = 4
        static let todayRing: CGFloat = 232
        static let todayRingStroke: CGFloat = 18
        /// Space between two arcs of the Today ring, before the round caps.
        static let todayRingGap: CGFloat = 16
        /// Space between dots on the year grid.
        static let yearGap: CGFloat = 2
        static let iconSocket: CGFloat = 40
        /// The week of pegs along the bottom of a habit key.
        static let keyPeg: CGFloat = 10
        /// The largest peg on the Progress board; on narrow phones pegs shrink to fit 14 columns.
        static let boardPeg: CGFloat = 14
        /// The habit-symbol column on the Progress board.
        static let boardSymbol: CGFloat = 24
        /// The share of a peg an off day (not due) keeps: a pinhole in the board.
        static let pinholeRatio: CGFloat = 0.36
        /// An empty-socket row (add a habit) and the socket circle inside it.
        static let socketRow: CGFloat = 64
        static let socketCircle: CGFloat = 40
        /// The 30-day bar in a Progress habit row.
        static let rateBar: CGFloat = 6
        /// A choice key in Settings (check-in time, theme).
        static let settingsKey: CGFloat = 64
        /// A Settings row's symbol column.
        static let settingsSymbol: CGFloat = 28
        static let progressDot: CGFloat = 10
        static let choiceKey: CGFloat = 120
        static let planKey: CGFloat = 136
        /// The visible circle of a weekday key; its tap area stays 44 pt.
        static let dayKey: CGFloat = 38
        static let timelineDot: CGFloat = 16
        /// The dots mark in empty states, and its smaller form inside a card.
        static let emptyMark: CGFloat = 72
        static let emptyMarkSmall: CGFloat = 40
        /// Height of the week chart's plot, its axis column and the shortest bar it draws.
        static let chartHeight: CGFloat = 120
        static let chartAxis: CGFloat = 36
        static let chartMinBar: CGFloat = 4
        /// The year grid's weekday-letter column and month-label row.
        static let yearLabelColumn: CGFloat = 16
        static let yearMonthRow: CGFloat = 16
    }

    enum Opacity {
        static let pressed: Double = 0.7
        /// A key held under Reduce Motion, where the ring does not animate.
        static let held: Double = 0.6
        static let disabled: Double = 0.4
    }

    enum Line {
        static let hairline: CGFloat = 1
        /// The open ring of the next dot in the dots mark.
        static let ring: CGFloat = 4
        static let mark: CGFloat = 1.5
        static let outline: CGFloat = 2.5
        static let timeline: CGFloat = 2
        static let gridDash: [CGFloat] = [3, 4]
        /// Empty sockets and upcoming pegs.
        static let socketDash: [CGFloat] = [4, 4]
    }

    enum Shadow {
        static let radius: CGFloat = 1
        static let y: CGFloat = 2
        /// A peg seated in the Progress board: half the key's shadow.
        static let pegRadius: CGFloat = 0.5
        static let pegY: CGFloat = 1
    }

    enum Tracking {
        /// Screen titles only; small text is never tightened.
        static let display: CGFloat = -0.6
    }

    enum Typeface {
        private static let bold = "BricolageGrotesque-Bold"
        private static let semibold = "BricolageGrotesque-SemiBold"

        /// Hero numbers: streaks, done counts.
        static let numeral = Font.custom(bold, size: 64, relativeTo: .largeTitle)
        /// Numbers in stat tiles and rings.
        static let numeralSmall = Font.custom(bold, size: 26, relativeTo: .title2)
        /// Screen titles: set large and a little tight, the board's own voice.
        static let display = Font.custom(bold, size: 40, relativeTo: .largeTitle)
        /// Onboarding and paywall titles.
        static let title = Font.custom(bold, size: 28, relativeTo: .title)
        /// Card and section headings.
        static let heading = Font.custom(semibold, size: 20, relativeTo: .title3)
        static let body = Font.system(.body, design: .rounded)
        static let label = Font.system(.subheadline, design: .rounded, weight: .semibold)
        static let button = Font.system(.headline, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)
        static let captionStrong = Font.system(.footnote, design: .rounded, weight: .semibold)
        /// Chart axis labels only.
        static let axis = Font.system(.caption2, design: .rounded)
        static let axisStrong = Font.system(.caption2, design: .rounded, weight: .semibold)
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB, with an optional
    /// opacity per appearance.
    init(light: UInt32, dark: UInt32, lightOpacity: Double = 1, darkOpacity: Double = 1) {
        self.init(uiColor: UIColor { @Sendable traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(rgb: dark, alpha: darkOpacity)
                : UIColor(rgb: light, alpha: lightOpacity)
        })
    }
}

private extension UIColor {
    nonisolated convenience init(rgb: UInt32, alpha: Double) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: alpha
        )
    }
}
