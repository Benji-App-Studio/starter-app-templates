import SwiftUI

/// The only place colors, spacing, radii and type are defined.
/// Two worlds: the fixed dusk gradient (onboarding, paywall, the session player) and the
/// adaptive dawn/night gradient behind the tabs, designed together for light and dark.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Coral.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x2A0E08)
    /// Second brand colour for selection washes and charts.
    static let violet = Color(light: 0x6A45D9, dark: 0xB59CFF)

    static let pageTop = Color(light: 0xFFF1E8, dark: 0x150E33)
    static let pageBottom = Color(light: 0xEEE6FF, dark: 0x2B1450)
    static let surface = Color(light: 0xFFFFFF, dark: 0x251A4A)
    static let ink = Color(light: 0x1E1638, dark: 0xF5F0FF)
    static let secondary = Color(light: 0x5D5579, dark: 0xBDB3DB)
    static let muted = Color(light: 0x8C86A3, dark: 0x8A82A8)
    static let hairline = Color(light: 0x1E1638, dark: 0xF5F0FF).opacity(0.1)

    /// The fixed dusk world. Always dark, whatever the appearance setting.
    enum Dusk {
        static let top = Color(rgb: 0x160F3D)
        static let middle = Color(rgb: 0x3B1D6E)
        static let low = Color(rgb: 0x7C2C74)
        static let coral = Color(rgb: 0xFF7A59)
        static let peach = Color(rgb: 0xFFB38A)
        static let lilac = Color(rgb: 0xCDB8FF)
        static let ink = Color.white
        static let secondary = Color.white.opacity(0.74)
        static let card = Color.white.opacity(0.1)
        static let cardStroke = Color.white.opacity(0.14)
        /// A quieter wash for chips that float over the gradient.
        static let glass = Color.white.opacity(0.08)
        /// Text on a selected (white) card or the white pill button.
        static let onLight = Color(rgb: 0x1E1638)

        static let gradient = LinearGradient(
            colors: [top, middle, low], startPoint: .top, endPoint: .bottom)
    }

    /// The big Start button and score rings: coral through magenta to violet.
    static let breathGradient = LinearGradient(
        colors: [Color(rgb: 0xFF8A5C), Color(rgb: 0xE0457B), Color(rgb: 0x7B4BE0)],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    static let pageGradient = LinearGradient(
        colors: [pageTop, pageBottom], startPoint: .top, endPoint: .bottom)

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
        static let chip: CGFloat = 12
        static let control: CGFloat = 16
        static let card: CGFloat = 24
        /// The big dusk panels (the Home hero).
        static let panel: CGFloat = 32
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        /// Smallest tap target.
        static let tap: CGFloat = 44
        /// The round controls under the player orb.
        static let control: CGFloat = 52
        /// The white Start circle on Home and in the player.
        static let start: CGFloat = 132
        /// A small rendered icon inside a row or pill.
        static let icon: CGFloat = 28
    }

    enum Typeface {
        static let hero = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let display = Font.system(.title, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .semibold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let label = Font.system(.caption, design: .rounded, weight: .semibold)
        /// Counters, scores and timers.
        static let number = Font.system(.largeTitle, design: .rounded, weight: .bold).monospacedDigit()
        /// The plain half of a statement headline ("How you breathe").
        static let statement = Font.system(.title2, design: .default, weight: .semibold)
        /// The serif italic half of a statement headline ("shapes how you feel"). Ebbly's voice.
        static let emphasis = Font.system(.largeTitle, design: .serif, weight: .regular).italic()
        /// A smaller serif italic for quotes and accents inside a sentence.
        static let emphasisSmall = Font.system(.title2, design: .serif, weight: .regular).italic()
        /// A question on its own ("When would you like to breathe?").
        static let question = Font.system(.title, design: .default, weight: .bold)
        /// The lowercase wordmark in headers.
        static let wordmark = Font.system(.title3, design: .rounded, weight: .semibold)
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// A fixed color, the same in light and dark.
    init(rgb: UInt32) {
        self.init(uiColor: UIColor(rgb: rgb))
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
