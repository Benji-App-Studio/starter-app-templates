import SwiftUI

/// The only place colors, spacing, radii and type are defined. Night is the app's native state:
/// dark is designed first and light is its daytime version, not an inversion.
enum Theme {
    // Accent: play, the selected plan, the volume arc, the timer arc. Used rarely.
    static let accent = Color(light: 0x5B4BD6, dark: 0x8A7CFF)
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x0B0A1A)
    /// The deep violet the mesh rests on when no sound is in the mix.
    static let accentDeep = Color(light: 0xC9C2F2, dark: 0x3B2F8F)
    static let background = Color(light: 0xF4F2FB, dark: 0x0B0A1A)
    static let surface = Color(light: 0xFFFFFF, dark: 0x16142B)
    static let surfaceRaised = Color(light: 0xECE9F8, dark: 0x201D3A)
    static let ink = Color(light: 0x14122A, dark: 0xECEAF7)
    static let secondary = Color(light: 0x4A4666, dark: 0xB4B0CC)
    static let muted = Color(light: 0x6F6B8A, dark: 0x8C88A8)
    static let hairline = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.1)
    /// Quiet fill for round controls and rows.
    static let veil = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.06)
    /// The page color, half see-through: rows over the mesh sit on it so their text keeps its contrast.
    static let scrim = Color(light: 0xF4F2FB, dark: 0x0B0A1A).opacity(0.45)
    static let rested = Color(light: 0x16803C, dark: 0x6EE7A8)

    /// A control that cannot be used yet.
    static let disabledOpacity: Double = 0.4

    /// How much of its own hue a sound lends to a disc or the mesh. Low, so color reads as light.
    enum Tint {
        static let disc: Double = 0.22
        /// Share of the background mixed into each mesh color, so text on the mesh stays legible.
        static let meshShade: Double = 0.48
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let hero: CGFloat = 48
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let control: CGFloat = 14
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 56
        static let tapTarget: CGFloat = 44
        /// The paywall's Restore/Terms/Privacy row; onboarding reserves the same height under its button.
        static let linksRow: CGFloat = 44
        static let roundButton: CGFloat = 48
        static let playButton: CGFloat = 76
        static let soundDisc: CGFloat = 64
        static let arcWidth: CGFloat = 3
        static let timerDial: CGFloat = 264
        static let dialStroke: CGFloat = 8
        static let dialKnob: CGFloat = 26
        static let dialKnobRing: CGFloat = 3
        static let tickMajor: CGFloat = 2
        static let tickMinor: CGFloat = 1.5
        /// The big countdown and timer figures, before Dynamic Type scaling.
        static let numeral: CGFloat = 76
        static let dialNumeral: CGFloat = 64
        /// Height of the mix's level bars in a saved row at full volume.
        static let levelBar: CGFloat = 28
        static let levelBarWidth: CGFloat = 6
        static let swatch: CGFloat = 8
        static let chartHeight: CGFloat = 168
        static let emptyArt: CGFloat = 72
        static let symbolColumn: CGFloat = 28
    }

    enum Proportion {
        /// How much of the screen height the mesh covers behind the mixer and the paywall.
        static let mesh: CGFloat = 0.66
        /// The drag distance for the full volume range on a sound disc, in points.
        static let volumeDragRange: CGFloat = 140
    }

    enum Typeface {
        /// Screen titles and onboarding questions: large and light, never bold.
        static let display = Font.system(.largeTitle, weight: .light)
        static let title = Font.system(.title2, weight: .light)
        static let statValue = Font.system(.title, weight: .light)
        static let headline = Font.system(.body, weight: .medium)
        static let body = Font.system(.body)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)

        /// The ultralight figures in the hero and the dial. `size` comes from a `@ScaledMetric`.
        static func numeral(_ size: CGFloat) -> Font {
            .system(size: size, weight: .ultraLight)
        }
    }
}
