import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. Light is designed first, as in
/// the reference: an airy off-white page, white cards, one blue for actions and progress, and a warm
/// apricot for highlights (rewards, the streak flame, offers). Dark keeps the same roles on navy.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Buttons, the ring, selections.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    /// A pale wash of the accent behind selected rows, chips and the active tab.
    static let accentSoft = Color(light: 0xE6EDFB, dark: 0x1C2A4D)
    /// Rewards, streaks, offers and the "best value" badge. Ink on apricot reads at about 9:1.
    static let apricot = Color(light: 0xF59A52, dark: 0xF5A66A)
    static let apricotSoft = Color(light: 0xFDEBDC, dark: 0x3A2A1E)
    /// Apricot dark enough for small text on white (about 4.6:1).
    static let apricotInk = Color(light: 0xB55A12, dark: 0xF5A66A)
    static let onApricot = Color(light: 0x2A1606, dark: 0x2A1606)
    /// A reached goal, a completed task, water. Never decoration.
    static let success = Color(light: 0x1F8A5B, dark: 0x4CC38A)
    static let successSoft = Color(light: 0xDDF3E8, dark: 0x173527)
    static let water = Color(light: 0x2B8FD6, dark: 0x5DB3F0)
    static let star = Color(light: 0xD99A0B, dark: 0xF5C04A)
    static let danger = Color(light: 0xC2413D, dark: 0xE5635F)

    static let background = Color(light: 0xF5F6FA, dark: 0x0E1220)
    static let surface = Color(light: 0xFFFFFF, dark: 0x181D2E)
    /// Fields and the inside of cards (a rule, a picker well).
    static let well = Color(light: 0xEEF0F6, dark: 0x22283C)
    static let ink = Color(light: 0x141A2E, dark: 0xEEF1FA)
    static let muted = Color(light: 0x5D6582, dark: 0x9AA1BB)
    static let track = Color(light: 0xE3E7F0, dark: 0x262D45)
    static let hairline = Color(light: 0xE1E4EC, dark: 0x2A3150)
    /// The fill under the hero pages in onboarding ("Let's go!").
    static let hero = Color(light: 0xFFE2A8, dark: 0x3B3020)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let gutter: CGFloat = 20
        /// Between answer rows.
        static let optionGap: CGFloat = 10
    }

    enum Radius {
        static let small: CGFloat = 12
        static let row: CGFloat = 16
        static let card: CGFloat = 24
    }

    nonisolated enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 2
        static let ring: CGFloat = 18
        static let compactRing: CGFloat = 10
        static let chart: CGFloat = 3
    }

    /// The largest text size for chrome drawn inside a fixed shape (the ring centre, the stats
    /// pill, charts) and for pinned bottom bars, so a bar never covers the content. Everything
    /// else grows with the user's setting.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    /// The largest text size inside drawn illustrations (the onboarding visuals, the plan-ready
    /// projection and the discount wheel). They are pictures with their own accessibility labels,
    /// so their sample text stops growing here.
    static let illustrationTypeLimit = DynamicTypeSize.xxxLarge

    enum Size {
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        static let optionHeight: CGFloat = 58
        static let icon: CGFloat = 24
        static let iconWell: CGFloat = 40
        static let check: CGFloat = 24
        static let progressBar: CGFloat = 5
        /// The segmented onboarding progress bar stays short and centred.
        static let progressWidth: CGFloat = 196
        static let backButton: CGFloat = 34
        static let backGlyph: CGFloat = 14
        /// The small pictures at the start of an answer row.
        static let optionArt: CGFloat = 30
        static let tallyArt: CGFloat = 18
        static let heroArt: CGFloat = 220
        static let stepArt: CGFloat = 160
        /// The big scene on the "Do you want …?" steps.
        static let sceneArt: CGFloat = 280
        /// The native wheels on the height and weight steps, tall enough for five whole rows.
        static let pickerWheel: CGFloat = 216
        /// Pip inside a statement quote card.
        static let quoteArt: CGFloat = 200
        /// Today's tracker rings.
        static let trackerRing: CGFloat = 60
        static let trackerStroke: CGFloat = 5
        static let trackerGlyph: CGFloat = 20
        /// The outlined "No" beside a wide "Yes".
        static let narrowButton: CGFloat = 112
        /// The opening quote mark on statement cards (a symbol, fixed so it never crowds the text).
        static let quoteMark: CGFloat = 26
        static let smallArt: CGFloat = 96
        static let fastRing: CGFloat = 260
        static let cardRing: CGFloat = 120
        static let recipeArt: CGFloat = 112
        static let recipeCard: CGFloat = 168
        static let demoRing: CGFloat = 200
        static let gauge: CGFloat = 220
        static let chart: CGFloat = 160
        static let wheel: CGFloat = 180
        static let stageIcon: CGFloat = 32
        static let tile: CGFloat = 96
        static let plate: CGFloat = 72
        static let tabHeader: CGFloat = 44
    }

    enum Typeface {
        static let display = Font.custom("Sora-SemiBold", size: 30, relativeTo: .largeTitle)
        static let title = Font.custom("Sora-SemiBold", size: 24, relativeTo: .title)
        static let title2 = Font.custom("Sora-SemiBold", size: 20, relativeTo: .title2)
        static let timer = Font.custom("Sora-SemiBold", size: 40, relativeTo: .largeTitle)
        static let bigNumber = Font.custom("Sora-SemiBold", size: 48, relativeTo: .largeTitle)
        static let stat = Font.custom("Sora-SemiBold", size: 22, relativeTo: .title2)
        static let light = Font.custom("Sora-Light", size: 17, relativeTo: .body)
        static let headline = Font.system(.headline, design: .rounded)
        /// Answer rows: lighter than a headline so a stack of options reads calmly.
        static let option = Font.system(.body, design: .rounded).weight(.medium)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        /// Small print inside tight shapes (the billed total under a plan column's weekly price).
        static let fine = Font.system(.caption)
        static let badge = Font.system(.caption, design: .rounded).weight(.bold)
        /// The tiny uppercase line on top of a plan column.
        static let microBadge = Font.system(.caption2, design: .rounded).weight(.heavy)
    }

    /// Press feedback: every tappable card and button dims and settles a little, no movement.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.85
    }

    /// Disabled controls keep their shape and drop to this opacity.
    static let disabledOpacity: Double = 0.4
}
