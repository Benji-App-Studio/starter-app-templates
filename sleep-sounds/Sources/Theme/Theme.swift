import SwiftUI

/// The only place colors, spacing, radii and type are defined. Night is the app's native state:
/// dark is designed first and light is its daytime version, not an inversion.
enum Theme {
    private static let night: UInt32 = 0x0B0A1A
    private static let day: UInt32 = 0xF4F2FB

    /// Play, the selected plan, the timer arc. Used rarely. Set in `Config/App.xcconfig`
    /// (ACCENT_LIGHT, ACCENT_DARK); every other accent tone below derives from it.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    static let onAccent = Color(light: 0xFFFFFF, dark: night)
    /// The deep shade of the accent the mesh rests on when no sound is in the mix.
    static let accentDeep = Color(
        light: blend(AppConfig.accentLight, toward: day, by: 0.72),
        dark: blend(AppConfig.accentDark, toward: night, by: 0.55)
    )
    static let background = Color(light: day, dark: night)
    static let surface = Color(light: 0xFFFFFF, dark: 0x16142B)
    static let surfaceRaised = Color(light: 0xECE9F8, dark: 0x201D3A)
    static let ink = Color(light: 0x14122A, dark: 0xECEAF7)
    static let secondary = Color(light: 0x4A4666, dark: 0xB4B0CC)
    static let muted = Color(light: 0x6F6B8A, dark: 0x8C88A8)
    static let hairline = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.1)
    /// Quiet fill for round controls and rows.
    static let veil = Color(light: 0x14122A, dark: 0xECEAF7).opacity(0.06)
    /// The page color, half see-through: rows over the mesh sit on it so their text keeps its contrast.
    static let scrim = Color(light: day, dark: night).opacity(0.45)
    static let rested = Color(light: 0x16803C, dark: 0x6EE7A8)
    /// Rows that delete data. Paired with a trash symbol and a confirm, never colour alone.
    static let danger = Color(light: 0xB3261E, dark: 0xFF9B8F)

    /// A control that cannot be used yet.
    static let disabledOpacity: Double = 0.4

    /// How much of its own hue a sound lends to a disc or the mesh. Low, so color reads as light.
    enum Tint {
        static let disc: Double = 0.22
        /// Share of the background mixed into each mesh color, so text on the mesh stays legible.
        static let meshShade: Double = 0.48
        /// The accent wash behind a selected onboarding answer.
        static let selection: Double = 0.16
        /// The part of tonight's band that has already played.
        static let elapsed: Double = 0.35
        /// The usual-start line across the night chart.
        static let usualLine: Double = 0.6
        /// The level bars drawn in ink over a mix tile's light.
        static let tileBars: Double = 0.85
    }

    /// Line widths for hairlines, selected edges and the chart grid.
    enum Stroke {
        static let hairline: CGFloat = 1
        static let selected: CGFloat = 1.5
        static let gridDash: [CGFloat] = [2, 4]
        /// The outline of an empty slot: tonight's planned night, a mix not saved yet.
        static let slotDash: [CGFloat] = [4, 4]
    }

    /// Press and hold feedback: a slight dim and settle, or a slight lift while a level is dragged.
    enum Press {
        static let scale: CGFloat = 0.97
        static let opacity: Double = 0.8
        static let lift: CGFloat = 1.06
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
        static let tickLengthMajor: CGFloat = 12
        static let tickLengthMinor: CGFloat = 6
        /// The big countdown and timer figures, before Dynamic Type scaling.
        static let numeral: CGFloat = 76
        static let dialNumeral: CGFloat = 64
        /// Height of the mix's level bars in a saved row at full volume.
        static let levelBar: CGFloat = 28
        static let levelBarWidth: CGFloat = 6
        static let swatch: CGFloat = 8
        /// The plot of the night chart: one column per night, the clock running down it.
        static let skyHeight: CGFloat = 208
        /// Width of one night's window in the chart.
        static let skyBar: CGFloat = 14
        /// The clock labels to the left of the night chart, before Dynamic Type scaling.
        static let skyAxis: CGFloat = 48
        static let symbolColumn: CGFloat = 28
        /// Screen titles, before Dynamic Type scaling.
        static let masthead: CGFloat = 34
        /// Tonight's band: its thickness and the dot that marks how far the night has played.
        static let band: CGFloat = 10
        static let bandDot: CGFloat = 14
        /// A saved mix's tile of light.
        static let mixTile: CGFloat = 56
        /// An empty slot row is at least this tall, so it reads as a place for a row.
        static let slotRow: CGFloat = 72
        /// The bar under a night in the log that shows how long it played.
        static let nightBar: CGFloat = 4
    }

    enum Proportion {
        /// How much of the screen height the mesh covers behind the mixer and the paywall.
        static let mesh: CGFloat = 0.66
        /// The drag distance for the full volume range on a sound disc, in points.
        static let volumeDragRange: CGFloat = 140
        /// The timer readout keeps this many numeral heights, so switching modes never moves the page.
        static let readoutHeight: CGFloat = 1.6
        /// "All night" and "Paused" are words, set smaller than the digits they replace.
        static let readoutWord: CGFloat = 0.6
        /// A saved mix's quietest bar is still this share of the full height, so it stays visible.
        static let levelBarFloor: Double = 0.35
        /// The fade at the end of tonight's band never draws thinner than this share of it.
        static let fadeFloor: Double = 0.04
        /// A night in the log never draws its bar shorter than this share of the longest.
        static let nightBarFloor: Double = 0.04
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
        /// The mix's name over the mesh: the titles' expanded voice at a size that fits two lines.
        static let mixName = Font.system(.title2, weight: .light).width(.expanded)
        /// Section titles inside a screen: the masthead's expanded width at a reading size.
        static let section = Font.system(.title3, weight: .light).width(.expanded)

        /// Screen titles: SF Pro expanded, light. Wide, airy letters for a slow, dark room.
        /// `size` comes from a `@ScaledMetric`.
        static func masthead(_ size: CGFloat) -> Font {
            .system(size: size, weight: .light).width(.expanded)
        }

        /// The ultralight figures in the hero and the dial. `size` comes from a `@ScaledMetric`.
        static func numeral(_ size: CGFloat) -> Font {
            .system(size: size, weight: .ultraLight)
        }
    }

    /// `hex` moved `fraction` of the way to `target`, channel by channel (0xRRGGBB).
    private static func blend(_ hex: UInt32, toward target: UInt32, by fraction: Double) -> UInt32 {
        func channel(_ value: UInt32, _ shift: UInt32) -> Double { Double((value >> shift) & 0xFF) }
        return ([16, 8, 0] as [UInt32]).reduce(UInt32(0)) { result, shift in
            let mixed = channel(hex, shift) + (channel(target, shift) - channel(hex, shift)) * fraction
            return result | (UInt32(mixed.rounded()) << shift)
        }
    }
}
