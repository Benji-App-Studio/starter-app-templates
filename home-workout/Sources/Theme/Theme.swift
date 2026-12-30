import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together:
/// a bold signal red on warm white by day, on deep navy at night, with navy ink that matches the
/// outlines of Juno and Remy.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    /// A pale red wash behind selected rows and chips.
    static let accentSoft = Color(light: 0xFCE4E3, dark: 0x3A1D27)
    static let background = Color(light: 0xF7F5F2, dark: 0x0F1224)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1A1E36)
    /// A recessed fill for wells, tracks and the art stage.
    static let well = Color(light: 0xEFECE8, dark: 0x242944)
    static let ink = Color(light: 0x1B1F3B, dark: 0xEEF0F7)
    static let secondary = Color(light: 0x555A72, dark: 0xA9AEC4)
    static let muted = Color(light: 0x83879B, dark: 0x7A7F98)
    static let hairline = Color(light: 0x1B1F3B, dark: 0xEEF0F7).opacity(0.1)
    /// The rest phase in the player, so a rest never reads as work.
    static let rest = Color(light: 0x2D6CDF, dark: 0x6F9BF0)
    /// A finished day on the calendar and the week strip.
    static let done = Color(light: 0x1F9D6B, dark: 0x4CC99A)
    /// The player's field during rests. The same in both appearances so white text keeps its contrast.
    static let restField = Color(light: 0x2D6CDF, dark: 0x2D6CDF)
    /// Secondary text on an accent or rest field (the player, headers, the paywall hero).
    static let onAccentSecondary = Color.white.opacity(0.82)
    /// A warm yellow for the move count on the player's red and blue fields. Large text only.
    static let highlight = Color(light: 0xFFE38A, dark: 0xFFE38A)
    /// Grouped rows sit on this in both appearances (toggles, lists inside a step).
    static let grouped = Color(light: 0xFFFFFF, dark: 0x1A1E36)

    /// Above this the dense rows (week strip, calendar, header) stop growing; text elsewhere keeps going.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Left and right margin for all screen content. The same as the system's lists and large
        /// titles, so every screen lines up.
        static let gutter: CGFloat = 16
    }

    enum Radius {
        static let control: CGFloat = 12
        /// Grouped rows: toggles, lists inside a step.
        static let group: CGFloat = 14
        static let card: CGFloat = 20
        /// The big surfaces: the goal card, today's workout, the plan cards on the paywall.
        static let hero: CGFloat = 26
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 52
        static let tapTarget: CGFloat = 44
        static let iconWell: CGFloat = 40
        static let optionHeight: CGFloat = 64
        static let progressBar: CGFloat = 6
        static let heart: CGFloat = 22
    }

    enum Stroke {
        static let selected: CGFloat = 2
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .default, weight: .bold)
        /// The question on an onboarding step: short, centred, one or two lines.
        static let question = Font.system(.title2, design: .default, weight: .bold)
        static let title = Font.system(.title2, design: .default, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        /// Small labels on chips and badges.
        static let badge = Font.system(.caption, design: .default, weight: .semibold)
        /// The player countdown. Rounded so the digits feel friendly at a glance.
        static let timer = Font.system(size: 72, weight: .bold, design: .rounded)
        static let stat = Font.system(.title, design: .rounded, weight: .bold)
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
