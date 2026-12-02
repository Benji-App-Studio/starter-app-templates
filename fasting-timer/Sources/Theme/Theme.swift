import SwiftUI

/// The only place colors, spacing, radii and type are defined. Dark is designed first: a night sky
/// with one hue shifting in tone, dawn blue for the hero arc and the one primary action, and gold
/// only for a reached goal. Light is a pale dawn, not an inverted night.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Everything dawn blue reads this.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    /// The goal: the marker, the arc and the streak once a goal is reached. Never decoration.
    static let gold = Color(light: 0x946508, dark: 0xF2B84B)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    /// Top of the sky.
    static let background = Color(light: 0xF3F4F8, dark: 0x0B0F1E)
    /// Bottom of the sky: the same hue, one tone lighter.
    static let horizon = Color(light: 0xE8ECF6, dark: 0x111830)
    /// The horizon at the end of a fast. The sky drifts toward it as the hours fill.
    static let dawn = Color(light: 0xD9E2F6, dark: 0x1B2748)
    /// List rows inside the History and Settings sheets.
    static let surface = Color(light: 0xFFFFFF, dark: 0x141A2E)

    static let ink = Color(light: 0x0E1326, dark: 0xEEF1FA)
    static let muted = Color(light: 0x5C6480, dark: 0x8D93AD)
    /// The empty ring and the hour ticks not yet passed.
    static let track = Color(light: 0xDCE1EE, dark: 0x1F2744)
    /// Dividers. Solid, so they stay visible on the night sky as well as on the surface rows.
    static let hairline = Color(light: 0xD8DCE8, dark: 0x2A3150)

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
        /// Onboarding answers and other glass rows.
        static let row: CGFloat = 24
    }

    /// Line weights that are not part of the ring.
    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        /// The dashed goal line across the week chart.
        static let goalLine: CGFloat = 1
        static let goalDash: [CGFloat] = [4, 5]
    }

    /// How strongly the dawn blue tints a selected glass control, and the quieter neutral steps.
    enum Tint {
        static let selected: Double = 0.3
        /// A day in the week chart with some hours that did not reach the goal.
        static let partialDay: Double = 0.4
        static let goalLine: Double = 0.5
        /// A row that cannot be used right now (Restore while a restore runs).
        static let disabled: Double = 0.5
    }

    /// The moon that stands for one night: lit by the share of its goal, full and gold once reached.
    nonisolated enum Moon {
        /// A night short of its goal never looks full, so a full moon always means a reached goal.
        static let partialCap: Double = 0.8
        /// The dawn ring around today's moon, and the gap between it and the disc.
        static let todayRing: CGFloat = 1.5
        static let todayGap: CGFloat = 2
        /// The dashed outline of the empty slot in History ("Log a past fast").
        static let slotStroke: CGFloat = 1.5
        static let slotDash: [CGFloat] = [3, 3]
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// The links row under the primary button (Restore, Terms, Privacy), reserved on onboarding.
        static let linksRow: CGFloat = 44
        static let tapTarget: CGFloat = 44
        /// The title line of the week above the ring.
        static let weekTitle: CGFloat = 20
        /// One night in the week above the ring, today's dawn ring included.
        static let weekMoon: CGFloat = 28
        /// The moon at the start of a History row.
        static let rowMoon: CGFloat = 28
        /// The dial inside the hold button.
        static let holdDial: CGFloat = 32
        static let chipHeight: CGFloat = 60
        /// Glass rows: onboarding answers and paywall plans.
        static let optionHeight: CGFloat = 56
        /// History rows.
        static let listRow: CGFloat = 64
        /// Settings rows.
        static let settingsRow: CGFloat = 52
        /// The fixed column for a row's symbol in Settings, so every title starts on one line.
        static let iconColumn: CGFloat = 28
        static let onboardingRing: CGFloat = 152
        static let paywallRing: CGFloat = 128
        /// The 24-hour dial of the plan in Settings.
        static let planDial: CGFloat = 136
        /// The colour key beside "Fasting" and "Eating" under the plan dial.
        static let swatch: CGFloat = 8
        static let promptArt: CGFloat = 120
        static let weekChart: CGFloat = 168
        /// The value and weekday bands above and below the week chart's bars.
        static let chartLabel: CGFloat = 20
        static let weekBar: CGFloat = 20
        /// A day with no hours still shows a stub of bar.
        static let emptyBar: CGFloat = 4
        /// Width the start time keeps between its minus and plus buttons (scales with text size).
        static let startTimeValue: CGFloat = 84
    }

    nonisolated enum Ring {
        static let stroke: CGFloat = 14
        static let compactStroke: CGFloat = 10
        static let tickGap: CGFloat = 8
        static let tickLength: CGFloat = 7
        static let tickWidth: CGFloat = 1.5
        static let majorTickWidth: CGFloat = 2.5
        /// The goal marker's ring around its dot.
        static let markerBorder: CGFloat = 3
        /// Share of the hole's diameter the centre labels may use.
        static let holeFill: CGFloat = 0.84
        static let holdStroke: CGFloat = 3
    }

    enum Typeface {
        /// Sheet titles ("History", "Settings"): Sora Light at display size, scaling with text size.
        static let display = Font.custom("Sora-Light", size: 34, relativeTo: .largeTitle)
        /// The running clock and the plan ratio inside the ring.
        static let timer = Font.custom("Sora-Light", size: 64, relativeTo: .largeTitle)
        /// Onboarding questions and the paywall headline.
        static let title = Font.custom("Sora-Light", size: 26, relativeTo: .title)
        static let stat = Font.custom("Sora-Light", size: 30, relativeTo: .title)
        static let fact = Font.custom("Sora-Light", size: 24, relativeTo: .title2)
        static let ratio = Font.custom("Sora-SemiBold", size: 17, relativeTo: .headline)
        static let label = Font.custom("Sora-SemiBold", size: 15, relativeTo: .subheadline)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
    }
}
