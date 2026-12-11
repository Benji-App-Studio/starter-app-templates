import SwiftUI

/// The only place colours, spacing, radii and type are defined. Light (warm ivory paper) and dark
/// (late-evening plum) are designed together; the pastels have a deep twin for dark mode.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1A1326)
    /// A soft wash of the accent for selected chips and badges.
    static let accentSoft = Color(light: 0xECE6FB, dark: 0x352C4F)
    static let background = Color(light: 0xFBF7F2, dark: 0x16121D)
    static let surface = Color(light: 0xFFFFFF, dark: 0x221C2B)
    /// A second card level: option rows, fields and the tab of a sheet.
    static let raised = Color(light: 0xF3EEE7, dark: 0x2C2537)
    static let ink = Color(light: 0x231A33, dark: 0xF4F0FA)
    static let secondary = Color(light: 0x5E5470, dark: 0xBDB4CC)
    static let muted = Color(light: 0x7F768C, dark: 0x8E859C)
    static let hairline = Color(light: 0x231A33, dark: 0xF4F0FA).opacity(0.1)
    /// Onboarding progress and done ticks.
    static let success = Color(light: 0x2E9466, dark: 0x6FD3A2)
    /// The streak flame.
    static let flame = Color(light: 0xE0702A, dark: 0xFFA463)
    static let danger = Color(light: 0xC2334D, dark: 0xFF7A8E)
    /// The dark scrim behind full-screen players and the vision reel.
    static let night = Color(red: 0.07, green: 0.05, blue: 0.1)

    /// Soft card colours: entries, decks, onboarding answers, streak tiles.
    enum Pastel {
        static let butter = Color(light: 0xFFF1C2, dark: 0x4A4126)
        static let mint = Color(light: 0xD7F1E2, dark: 0x22412F)
        static let blush = Color(light: 0xFBDFE3, dark: 0x4C2A33)
        static let sky = Color(light: 0xDAE9FA, dark: 0x22344A)
        static let lilac = Color(light: 0xE6DFFB, dark: 0x342B4C)
        static let peach = Color(light: 0xFDE2CE, dark: 0x4A3226)
        static let all = [butter, mint, blush, sky, lilac, peach]

        static func at(_ index: Int) -> Color {
            all[((index % all.count) + all.count) % all.count]
        }
    }

    /// Strong backgrounds an affirmation card can wear, light text on each.
    enum Card {
        static let all: [UInt32] = [0x4B3A8F, 0x2F6E62, 0xB4495E, 0x2C4E86, 0xC9733A, 0x6B4A7A, 0x1F2A3A, 0x8A6A2E]
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let xxl: CGFloat = 40
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let chip: CGFloat = 10
        static let control: CGFloat = 14
        static let card: CGFloat = 20
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        static let tapTarget: CGFloat = 44
        static let optionRow: CGFloat = 58
        /// Spot icons in option rows and benefit lists.
        static let spot: CGFloat = 40
        /// The avatar button at the top left of every tab.
        static let avatar: CGFloat = 36
        static let heroArt: CGFloat = 200
        static let smallArt: CGFloat = 120
        static let progressBar: CGFloat = 4
        static let deckCard = CGSize(width: 132, height: 164)
        static let affirmationTile: CGFloat = 168
    }

    enum Typeface {
        /// Rounded headings: friendly, never shouty.
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .bold)
        static let title3 = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline, design: .rounded)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let subheadline = Font.system(.subheadline)
        static let caption = Font.system(.footnote)
        static let label = Font.system(.caption, design: .rounded, weight: .semibold)
        /// Journal prompts and entry text: the serif of a paper notebook.
        static let prompt = Font.system(.title2, design: .serif, weight: .semibold)
        static let page = Font.system(.body, design: .serif)
        static let quote = Font.system(.title3, design: .serif)
        static let affirmation = Font.system(.title, design: .rounded, weight: .bold)
        static let stat = Font.system(.title, design: .rounded, weight: .bold).monospacedDigit()
    }

    /// Text sizes above this break dense rows (paywall controls, tab headers); they cap here.
    static let denseTypeLimit = DynamicTypeSize.accessibility2
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { @Sendable traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    /// A fixed colour from 0xRRGGBB.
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
