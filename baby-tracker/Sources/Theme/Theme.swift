import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// Nestling's world: an oat-paper nursery, plum ink, a deep teal for actions and apricot for running timers.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Deep teal: buttons, selection, the "+" circles.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x10201E)
    /// Apricot: a timer that is running, the trial call to action.
    static let apricot = Color(light: 0xD96D40, dark: 0xF09A72)
    static let onApricot = Color(light: 0xFFFFFF, dark: 0x2A140A)
    static let apricotSoft = Color(light: 0xFBE3D3, dark: 0x3A2419)
    static let background = Color(light: 0xF6F0E6, dark: 0x16131A)
    static let surface = Color(light: 0xFFFDF9, dark: 0x221E27)
    /// The sliding pill of a switch, lighter than its track in both looks.
    static let pill = Color(light: 0xFFFDF9, dark: 0x4A4453)
    static let raised = Color(light: 0xEFE7DA, dark: 0x2C2732)
    /// A warm disc behind large line-art icons; it stays light in dark mode so the dark ink lines still read.
    static let artBackdrop = Color(light: 0xEFE7DA, dark: 0xE9E1D3)
    static let ink = Color(light: 0x2B2440, dark: 0xF0EBF5)
    static let secondary = Color(light: 0x645D74, dark: 0xB4ADC0)
    static let muted = Color(light: 0x8A8498, dark: 0x8A8396)
    static let hairline = Color(light: 0x2B2440, dark: 0xF0EBF5).opacity(0.1)
    /// The line around open rings and outlined buttons.
    static let outline = Color(light: 0x2B2440, dark: 0xF0EBF5).opacity(0.35)
    static let destructive = Color(light: 0xC2413B, dark: 0xF07B72)
    static let success = Color(light: 0x3E8E5E, dark: 0x7FCB98)

    /// Card and log-sheet header tints, one per activity family: saturated like a paper planner's colored tabs
    /// in light, deep and muted in dark.
    /// How much of a family's tint shows behind its drawing on a card.
    static let badgeStrength = 0.55
    /// How much of it colours a whole tile.
    static let tileStrength = 0.42

    /// Behind a mark that lies on a photo, and the mark itself.
    static let scrim = Color.black.opacity(0.5)
    static let onScrim = Color.white

    /// The light of the sunrise between onboarding and the app, from its edge inwards.
    enum Dawn {
        static let edge = Color(light: 0xF3A683, dark: 0x8A4B3A)
        static let middle = Color(light: 0xF9CF8E, dark: 0xA97B45)
        static let high = Color(light: 0xFBE9BF, dark: 0x4A3D22)
    }

    /// Milk in the bottle; it is multiplied over the glass, so both looks share one colour.
    enum Milk {
        static let breast = Color(light: 0xFFE9B8, dark: 0xFFE9B8)
        static let formula = Color(light: 0xF6D9A0, dark: 0xF6D9A0)
    }

    /// The bowl of the nest, by day and by night.
    enum Nest {
        static let day = Color(light: 0xFBE9BF, dark: 0x4A3D22)
        static let night = Color(light: 0x31406B, dark: 0x1E2848)
        static let star = Color(light: 0xF6DD93, dark: 0xF6DD93)
        static let yarn = Color(light: 0x8DBFEA, dark: 0x8DBFEA)
        /// The ink around everything woven into the nest, the same as in the drawings.
        static let line = Color(light: 0x2B2440, dark: 0x15111F)
    }

    enum Tint {
        static let feed = Color(light: 0xF3CF6A, dark: 0x5A4A1C)
        static let pump = Color(light: 0xF0AE9F, dark: 0x5A302A)
        static let diaper = Color(light: 0xE3D2B4, dark: 0x4A3E2C)
        static let sleep = Color(light: 0xADD2EE, dark: 0x233D55)
        static let routine = Color(light: 0xCBBDF0, dark: 0x3D3260)
        static let firsts = Color(light: 0xA9DCCF, dark: 0x1F4A41)
        static let growth = Color(light: 0xC2DFA3, dark: 0x334B25)
        static let health = Color(light: 0xD9C0EE, dark: 0x452F55)
        static let hydration = Color(light: 0xADD8EA, dark: 0x1D4352)
        static let nutrition = Color(light: 0xF3CF6A, dark: 0x5A4A1C)
        static let mood = Color(light: 0xC2DFA3, dark: 0x334B25)
        static let journal = Color(light: 0xE3D2B4, dark: 0x4A3E2C)
    }

    nonisolated enum Spacing {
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
        static let control: CGFloat = 14
        /// Inset form fields: barely rounded, so they read as paper rather than bubbles.
        static let field: CGFloat = 6
        static let card: CGFloat = 22
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        static let rowIcon: CGFloat = 36
        static let choice: CGFloat = 64
        static let minTap: CGFloat = 44
        static let bottle: CGFloat = 232
        static let sleepBowl: CGFloat = 148
        /// Each side of the nursing timer.
        static let sideTimer: CGFloat = 148
        static let tabBar: CGFloat = 62
        /// The nest on Activity, sun and moon included.
        static let nest: CGFloat = 268
        static let tileMark: CGFloat = 32
        /// The circle behind a day in the week strip.
        static let day: CGFloat = 38
        /// The widest a column of text gets.
        static let reading: CGFloat = 640
        /// The header every tab shares.
        static let header: CGFloat = 60
        /// The round and capsule buttons in headers; their tap area is `minTap`.
        static let headerButton: CGFloat = 38
        /// The soft square behind a drawing in a list row.
        static let badge: CGFloat = 44
        /// The round check at the end of a row that can be picked.
        static let mark: CGFloat = 28
        /// Height of a form or list row.
        static let row: CGFloat = 58
    }

    /// Serif (New York) for titles, row labels and the numbers that matter, set light and airy the way a
    /// paper journal reads; SF for values, buttons and everything people scan quickly.
    enum Typeface {
        /// The small label over a field that is filled in; the same face as `rowLabel`, so it can grow into it.
        static let fieldLabel = Font.system(.footnote, design: .serif)
        /// The app's name on the first screen. It doesn't grow: with very large text use `display`, which does.
        static let name = Font.system(size: 46, design: .serif)
        /// The largest text size for controls that must stay in one row.
        static let limit = DynamicTypeSize.xxxLarge
        static let display = Font.system(.largeTitle, design: .serif, weight: .regular)
        static let title = Font.system(.title, design: .serif, weight: .regular)
        static let cardTitle = Font.system(.title2, design: .serif, weight: .regular)
        /// Left-hand labels in form rows and list rows ("Start time", "Family").
        static let rowLabel = Font.system(.title3, design: .serif, weight: .regular)
        static let timer = Font.system(size: 52, weight: .light, design: .serif).monospacedDigit()
        static let metric = Font.system(.title2, design: .serif, weight: .regular).monospacedDigit()
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let micro = Font.system(.caption)
    }
}
