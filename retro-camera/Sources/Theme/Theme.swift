import SwiftUI

/// The only place colors, spacing, radii and type are defined. Grainbox is a photo lab: warm print
/// paper in light mode, the darkroom in dark mode, and one tomato-red accent used rarely. The camera
/// and editor are always the darkroom, whatever the appearance.
nonisolated enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1B0E09)
    static let background = Color(light: 0xF4F1EB, dark: 0x121110)
    static let surface = Color(light: 0xFFFFFF, dark: 0x1C1A18)
    static let raised = Color(light: 0xE9E5DC, dark: 0x282522)
    static let ink = Color(light: 0x1B1916, dark: 0xF1EDE6)
    static let secondary = Color(light: 0x5E5A53, dark: 0xA8A29A)
    static let muted = Color(light: 0x8E8980, dark: 0x7A746C)
    static let hairline = Color(light: 0x1B1916, dark: 0xF1EDE6).opacity(0.1)
    /// Gold for the Pro mark on locked films and tools.
    static let pro = Color(light: 0xB7862A, dark: 0xE3B45A)

    /// The darkroom: camera, editor and collage canvas chrome. Fixed, not adaptive.
    enum Darkroom {
        static let background = Color(red: 0.055, green: 0.051, blue: 0.047)
        static let panel = Color(red: 0.11, green: 0.10, blue: 0.094)
        static let control = Color(red: 0.18, green: 0.17, blue: 0.16)
        static let ink = Color(red: 0.95, green: 0.93, blue: 0.90)
        static let secondary = Color(red: 0.66, green: 0.63, blue: 0.60)
        static let accent = Color(red: 1.0, green: 0.48, blue: 0.32)
        /// Print paper: the white of a print's border and of text set over photos.
        static let paper = Color(red: 0.98, green: 0.96, blue: 0.92)
        /// Ink for captions written on print paper.
        static let paperInk = Color(red: 0.17, green: 0.15, blue: 0.13)
        /// A dark band behind paper-coloured text set over a photo, so the text also reads where
        /// the photo is pale (a white border, a bright sky).
        static let scrim = Color.black.opacity(0.5)
        /// The cool grey of a photo as shot, for the Before mark.
        static let unfiltered = Color(red: 0.42, green: 0.48, blue: 0.56)
        /// The aperture blades: two near-blacks and the light on an edge.
        static let blade = Color(red: 0.075, green: 0.07, blue: 0.066)
        static let bladeAlternate = Color(red: 0.1, green: 0.093, blue: 0.088)
        static let bladeEdge = Color(red: 0.34, green: 0.32, blue: 0.30)
        /// The clear part of a strip of film and the words printed on it.
        static let filmBase = Color(red: 0.06, green: 0.045, blue: 0.035)
        static let filmPrint = Color(red: 0.93, green: 0.62, blue: 0.25)
    }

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
        /// For a row of 44 pt buttons that draw a 36 pt disc: puts the disc's edge on the gutter.
        static let discGutter: CGFloat = 16
    }

    enum Radius {
        static let chip: CGFloat = 8
        static let control: CGFloat = 12
        static let card: CGFloat = 20
        /// Prints are nearly square-cornered, like paper.
        static let print: CGFloat = 4
        /// Tall cells in the roll, mixes and templates.
        static let cell: CGFloat = 12
        /// Sheets of art: banners, the empty-state card, the viewfinder card.
        static let sheet: CGFloat = 24
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        static let shutter: CGFloat = 76
        static let tap: CGFloat = 44
        static let tabBar: CGFloat = 60
        /// The last print and the photo picker, either side of the shutter.
        static let cameraControl: CGFloat = 52
    }

    enum Typeface {
        /// New York for titles: the voice of a photo lab's handwritten envelope.
        static let display = Font.system(.largeTitle, design: .serif, weight: .semibold)
        /// Centred titles set over photos (onboarding) and the paywall's hero lines.
        static let hero = Font.system(.title, design: .serif, weight: .bold)
        /// The centred tab mastheads ("Your roll"), like the name written on a lab envelope.
        static let masthead = Font.system(.title2, design: .serif, weight: .bold).italic()
        static let title = Font.system(.title2, design: .serif, weight: .semibold)
        static let sectionTitle = Font.system(.title3, design: .serif, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let label = Font.system(.caption, weight: .medium)
    }
}

extension Color {
    /// A color that follows the light/dark appearance. Hex values as 0xRRGGBB.
    nonisolated init(light: UInt32, dark: UInt32) {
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
