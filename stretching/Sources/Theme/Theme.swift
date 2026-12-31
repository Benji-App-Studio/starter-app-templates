import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together:
/// plum on warm oat paper by day, on deep aubergine at night. Ink matches the aubergine outlines of
/// Noa's illustrations, so text and art read as one hand.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK).
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1E1224)
    /// A pale plum wash behind selected rows, chips and the art stage.
    static let accentSoft = Color(light: 0xF2E7F4, dark: 0x3A2442)
    static let background = Color(light: 0xF7F3EF, dark: 0x140E18)
    static let surface = Color(light: 0xFFFFFF, dark: 0x211926)
    /// A recessed fill for wells, tracks and empty photo slots.
    static let well = Color(light: 0xEEE7E8, dark: 0x2E2434)
    static let ink = Color(light: 0x2B1B33, dark: 0xF3ECF5)
    static let secondary = Color(light: 0x5F5167, dark: 0xBCB0C3)
    static let muted = Color(light: 0x8A7E90, dark: 0x8C8093)
    static let hairline = Color(light: 0x2B1B33, dark: 0xF3ECF5).opacity(0.1)
    /// The border of an answer box or a form field that is not chosen or active.
    static let outline = Color(light: 0x2B1B33, dark: 0xF3ECF5).opacity(0.18)
    /// Difficulty bolts and points.
    static let bolt = Color(light: 0xC77A12, dark: 0xF2B54A)
    /// A finished day, a saved class.
    static let done = Color(light: 0x2E8B62, dark: 0x5FCB96)
    /// The Apple Health symbol.
    static let heart = Color(light: 0xE0245E, dark: 0xFF4F7E)

    /// The class player is always dark, like a dimmed studio, whatever the app appearance.
    enum Player {
        static let background = Color(light: 0x1B1220, dark: 0x120B16)
        /// A raised tile on the dark page.
        static let stage = Color(light: 0x2B1E33, dark: 0x23182B)
        static let ink = Color(light: 0xF6EFF8, dark: 0xF6EFF8)
        static let secondary = Color(light: 0xC3B4CB, dark: 0xC3B4CB)
        static let control = Color(light: 0x3A2B44, dark: 0x34263D)
        static let accent = Color(light: 0xD9A6EC, dark: 0xD9A6EC)
    }

    /// The room when a class starts.
    enum Lights {
        /// Laid over the room as a filter, so the room keeps its own colours.
        static let down = Color(light: 0x5B4660, dark: 0x5B4660)
        static let lamp = Color(light: 0xF6B36B, dark: 0xF6B36B)
    }

    /// Above this the dense rows (day circles, stat tiles, header) stop growing; text elsewhere keeps going.
    static let denseTypeLimit = DynamicTypeSize.accessibility1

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
        static let card: CGFloat = 22
        /// The page that lies over the room.
        static let sheet: CGFloat = 30
        /// Answer boxes, form fields and the compact buttons beside them.
        static let option: CGFloat = 12
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        static let tapTarget: CGFloat = 44
        static let iconWell: CGFloat = 40
        /// An answer box or a form field.
        static let optionHeight: CGFloat = 50
        static let progressBar: CGFloat = 6
        static let avatar: CGFloat = 36
        /// A class picture in a list, a little wider than tall.
        static let classThumb = CGSize(width: 108, height: 84)
        static let photoTile: CGFloat = 96
        static let ring: CGFloat = 112
        static let ringStroke: CGFloat = 7
    }

    enum Stroke {
        static let selected: CGFloat = 2
    }

    enum Typeface {
        static let display = Font.system(.largeTitle, design: .rounded, weight: .bold)
        /// The pose you are in, big enough to read from the mat.
        static let pose = Font.system(.title, design: .rounded, weight: .bold)
        static let title = Font.system(.title2, design: .rounded, weight: .bold)
        static let section = Font.system(.title3, design: .rounded, weight: .semibold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        /// Small labels on chips and badges.
        static let badge = Font.system(.caption, design: .rounded, weight: .semibold)
        /// The player countdown and the stat tiles.
        static let timer = Font.system(size: 34, weight: .bold, design: .rounded)
        static let stat = Font.system(.title2, design: .rounded, weight: .bold)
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
