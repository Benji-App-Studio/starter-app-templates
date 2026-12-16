import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together.
enum Theme {
    /// Marigold, set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    /// Text stops growing here so the shelf, the canvas tools and the cards keep their shape.
    static let typeLimit = DynamicTypeSize.accessibility1
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Ink on marigold. Dark in both appearances: white on marigold fails contrast.
    static let onAccent = Color(light: 0x1C1A17, dark: 0x1C1A17)
    static let background = Color(light: 0xF6F3EC, dark: 0x141413)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1F1E1C)
    static let raised = Color(light: 0xEFEBE2, dark: 0x2A2926)
    static let ink = Color(light: 0x1C1A17, dark: 0xF1EEE7)
    static let secondary = Color(light: 0x5E5A52, dark: 0xADA89E)
    static let muted = Color(light: 0x8A857B, dark: 0x7C776E)
    static let hairline = Color(light: 0x1C1A17, dark: 0xF1EEE7).opacity(0.1)
    static let danger = Color(light: 0xB3261E, dark: 0xF2867E)

    /// The cutting-mat green behind the journal shelf on Home.
    static let desk = Color(light: 0x3F6B5A, dark: 0x1C2622)
    static let deskInk = Color(light: 0xFFFFFF, dark: 0xF1EEE7)
    static let deskSecondary = Color(light: 0xFFFFFF, dark: 0xF1EEE7).opacity(0.72)
    static let deskRaised = Color(light: 0xFFFFFF, dark: 0xFFFFFF).opacity(0.14)

    /// Behind onboarding, matching its dark desk illustrations.
    static let night = Color(light: 0x1C2622, dark: 0x1C2622)

    /// Around the page while drawing, in both appearances.
    static let studio = Color(light: 0x161518, dark: 0x161518)
    static let studioRaised = Color(light: 0x242327, dark: 0x242327)
    /// The drawer under the page that holds the swatches and the tools.
    static let studioDrawer = Color(light: 0x1E1D21, dark: 0x1E1D21)
    /// The rounded well the swatches sit in.
    static let studioWell = Color(light: 0x2C2B30, dark: 0x2C2B30)
    static let studioInk = Color(light: 0xF4F1EA, dark: 0xF4F1EA)
    static let studioSecondary = Color(light: 0xF4F1EA, dark: 0xF4F1EA).opacity(0.6)
    /// The paper itself. Always light: the drawing is made on it.
    static let paper = Color(light: 0xF7F4EE, dark: 0xF7F4EE)
    static let paperHex: UInt32 = 0xF7F4EE
    static let paperRule = Color(light: 0xC9C2B4, dark: 0xC9C2B4)

    /// The soft warm wash behind the paywall.
    static let paywallTop = Color(light: 0xFBE7C2, dark: 0x3A2D17)
    static let paywallBottom = Color(light: 0xF6F3EC, dark: 0x141413)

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
        static let small: CGFloat = 6
        static let control: CGFloat = 12
        static let card: CGFloat = 20
        /// Journal covers: a book has nearly square corners.
        static let cover: CGFloat = 8
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        /// The smallest tap target.
        static let tap: CGFloat = 44
        static let swatch: CGFloat = 30
        /// A tool standing in the tray, and how far an unpicked one sinks.
        static let toolWidth: CGFloat = 36
        static let toolHeight: CGFloat = 108
        static let toolTray: CGFloat = 96
        /// Width of a journal on the Home shelf. Height follows the 3:4 page.
        static let coverWidth: CGFloat = 228
        /// Height of the book stack at the top of the paywall.
        static let paywallHero: CGFloat = 150
        /// The filled disc behind a settings row symbol.
        static let settingsIcon: CGFloat = 30
        /// The large disc at the top of an explainer, like Private journals.
        static let introDisc: CGFloat = 88
    }

    enum Typeface {
        /// New York, bold: the notebook voice.
        static let display = Font.system(.largeTitle, design: .serif, weight: .bold)
        /// The regular-weight line that carries on from a display title, as on onboarding.
        static let lead = Font.system(.title, design: .serif)
        static let title = Font.system(.title2, design: .serif, weight: .bold)
        static let title3 = Font.system(.title3, design: .serif, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let subheadline = Font.system(.subheadline)
        static let caption = Font.system(.footnote)
        static let small = Font.system(.caption)
    }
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
        self.init(uiColor: UIColor(rgb: hex))
    }
}

extension UIColor {
    nonisolated convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }

    /// 0xRRGGBB of this color in sRGB.
    var rgbHex: UInt32 {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let clamp = { (value: CGFloat) in UInt32(max(0, min(255, (value * 255).rounded()))) }
        return clamp(red) << 16 | clamp(green) << 8 | clamp(blue)
    }
}
