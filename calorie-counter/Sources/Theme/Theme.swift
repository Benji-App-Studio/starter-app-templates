import SwiftUI

/// The only place colors, spacing, radii and type are defined. BiteCount reads like a friendly coach:
/// plum ink on white, soft lavender cards, a coral strawberry accent and one tint per quiz section.
/// Light and dark are designed together.
enum Theme {
    /// Strawberry coral: the calorie ring, the offer and Berry. Set in `Config/App.xcconfig`.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let paper = Color(light: 0xFFFFFF, dark: 0x15121C)
    /// Raised surfaces on paper: sheets, cards on tinted screens.
    static let surface = Color(light: 0xFFFFFF, dark: 0x211C2A)
    /// Titles and questions.
    static let ink = Color(light: 0x2B2340, dark: 0xF4F0F8)
    /// Body copy and option labels.
    static let body = Color(light: 0x4A4060, dark: 0xCDC6D9)
    /// Captions, links, units.
    static let muted = Color(light: 0x8C85A0, dark: 0x948DA3)
    /// The primary button fill and the text that sits on it.
    static let button = Color(light: 0x2B2340, dark: 0xF4F0F8)
    static let onButton = Color(light: 0xFFFFFF, dark: 0x1A1622)
    /// Option cards, fields and the back circle.
    static let card = Color(light: 0xF6F4FA, dark: 0x241F2E)
    static let cardPressed = Color(light: 0xECE9F2, dark: 0x2E2839)
    static let hairline = Color(light: 0xE8E5EE, dark: 0x332C3F)
    static let track = Color(light: 0xEEEBF3, dark: 0x2C2636)
    static let scrim = Color.black.opacity(0.45)

    static let leaf = Color(light: 0x4EAE5E, dark: 0x6FD07D)
    static let sky = Color(light: 0x5AB4E6, dark: 0x8FD0F5)
    static let sunny = Color(light: 0xF2B83B, dark: 0xF6CB63)
    static let tick = Color(light: 0x3FB15A, dark: 0x6FD07D)
    /// Tinted backgrounds: the Journal header, prediction screens, the sales page.
    static let blush = Color(light: 0xFCE4DF, dark: 0x35202A)
    static let skyTint = Color(light: 0xEAF6FD, dark: 0x17232D)
    static let peach = Color(light: 0xFDEBDC, dark: 0x3A2A22)
    static let peachDeep = Color(light: 0xF8CC92, dark: 0x6A4A2C)
    static let mint = Color(light: 0xDDF2EA, dark: 0x1B2E28)
    static let lemon = Color(light: 0xFFF6D2, dark: 0x332D1A)
    static let lilac = Color(light: 0xECE6FA, dark: 0x251E36)

    static let fat = Color(light: 0xE9A83A, dark: 0xF2C062)
    static let protein = Color(light: 0xE8708A, dark: 0xF08EA3)
    static let carbs = Color(light: 0x4FA9DE, dark: 0x83C8F0)
    static let fiber = Color(light: 0x5DB46C, dark: 0x7FCC8B)
    /// Over the target. Always paired with words.
    static let over = Color(light: 0xD2453A, dark: 0xF2766B)

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
        /// Screen side margin.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 8
        static let tile: CGFloat = 12
        static let field: CGFloat = 18
        static let card: CGFloat = 22
        static let sheet: CGFloat = 30
        static let panel: CGFloat = 32
    }

    enum Size {
        static let button: CGFloat = 56
        static let option: CGFloat = 60
        /// A one-line answer pill, like gender.
        static let pill: CGFloat = 40
        /// The pace slider's thick track and its grip thumb.
        static let paceTrack: CGFloat = 10
        static let paceThumb: CGFloat = 30
        /// The round illustration in a quiz "plan updated" sheet.
        static let feedbackBadge: CGFloat = 92
        static let target: CGFloat = 44
        static let checkbox: CGFloat = 20
        /// The quiz bar's height, and the width of a section that isn't the current one.
        static let progressBar: CGFloat = 3
        static let shortSegment: CGFloat = 24
        static let mealIcon: CGFloat = 52
        static let ring: CGFloat = 156
    }

    /// Serif display for headlines and numbers people should feel; rounded sans for everything else.
    /// Every face scales with Dynamic Type.
    enum Typeface {
        static let hero = Font.system(.largeTitle, design: .serif)
        static let display = Font.system(.title, design: .serif)
        static let displaySmall = Font.system(.title2, design: .serif)
        static let question = Font.system(.title2, design: .rounded)
        static let lead = Font.system(.title3, design: .rounded)
        static let body = Font.system(.body, design: .rounded)
        static let bodyBold = Font.system(.body, design: .rounded).weight(.semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let callout = Font.system(.callout, design: .rounded)
        static let footnote = Font.system(.footnote, design: .rounded)
        static let caption = Font.system(.caption, design: .rounded).weight(.medium)
        /// A typed number in the quiz's body form.
        static let field = Font.system(.title, design: .rounded)
        /// A plan's name and price on the paywall.
        static let planName = Font.system(.title3, design: .rounded).weight(.semibold)
        /// The quiz section chip.
        static let chip = Font.system(.subheadline, design: .rounded).weight(.semibold)
        static let button = Font.system(.headline, design: .rounded)
        static let number = Font.system(.title, design: .serif).monospacedDigit()
        static let bigNumber = Font.system(.largeTitle, design: .serif).monospacedDigit()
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
