import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
/// The look: warm ivory paper, deep forest ink and marigold, with gouache art.
enum Theme {
    /// Marigold. Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let background = Color(light: 0xFBF6EA, dark: 0x101812)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1A251D)
    static let ink = Color(light: 0x1D2B22, dark: 0xF1EEE2)
    static let secondary = Color(light: 0x56655B, dark: 0xA9B5AB)
    static let muted = Color(light: 0x7B877D, dark: 0x7E8A83)
    static let hairline = Color(light: 0x1D2B22, dark: 0xF1EEE2).opacity(0.10)
    /// The fine edge of a card that sits on the paper: a bright rim in light, a faint one in dark.
    static let cardStroke = Color(light: 0xFFFFFF, dark: 0x2E3A31)
    /// Answer cards and form rows on the onboarding paper.
    static let cardFill = Color(light: 0xFFFFFF, dark: 0x1A251D).opacity(0.72)
    /// The primary button and every selected mark: forest on ivory, marigold on dark.
    static let action = Color(light: 0x1F3A2B, dark: 0xF2B441)
    static let onAction = Color(light: 0xFBF6EA, dark: 0x14201A)
    /// Soft washes behind onboarding and empty states.
    static let petal = Color(light: 0xFBE3B0, dark: 0x3A2C10)
    static let sage = Color(light: 0xD5E0CC, dark: 0x1E2E24)
    static let success = Color(light: 0x2E7D55, dark: 0x6FCB9A)
    static let danger = Color(light: 0xB3402E, dark: 0xF08A78)
    static let star = Color(light: 0xD9920F, dark: 0xF2B441)
    /// Words over a photo or a dark color: warm ivory, never pure white, so they sit in the picture.
    static let onCard = Color(hex: 0xFFF7E8)
    static let cardChrome = Color.black.opacity(0.28)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 22
        /// Between answer cards in a list.
        static let optionGap: CGFloat = 14
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let control: CGFloat = 14
        /// The primary button and the answer cards share this corner.
        static let button: CGFloat = 14
        static let card: CGFloat = 20
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 52
        static let optionRow: CGFloat = 52
        /// A row inside a grouped form card (reminder times, switches).
        static let formRow: CGFloat = 50
        static let tapTarget: CGFloat = 44
        static let feedButton: CGFloat = 46
        static let mark: CGFloat = 24
        static let heroArt: CGFloat = 220
        static let spotArt: CGFloat = 150
        /// The share card is rendered at this size, then scaled.
        static let shareCard = CGSize(width: 360, height: 640)
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .serif, weight: .semibold)
        /// Question and page titles: a medium serif, quieter than a headline.
        static let title = Font.system(.title, design: .serif, weight: .medium)
        static let title2 = Font.system(.title2, design: .serif, weight: .semibold)
        static let title3 = Font.system(.title3, design: .serif, weight: .semibold)
        /// The line under a title.
        static let subtitle = Font.system(.callout, design: .rounded)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let callout = Font.system(.callout, design: .rounded)
        static let subheadline = Font.system(.subheadline, design: .rounded)
        static let caption = Font.system(.footnote, design: .rounded)
        static let label = Font.system(.caption, design: .rounded, weight: .semibold)
    }

    /// Chrome inside fixed shapes (feed buttons, tiles, the notification preview) stops growing here.
    static let denseTypeLimit = DynamicTypeSize.accessibility1
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// A fixed color from 0xRRGGBB.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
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
