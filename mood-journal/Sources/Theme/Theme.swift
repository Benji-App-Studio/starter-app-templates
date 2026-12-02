import SwiftUI

/// The only place colors, spacing, radii and type are defined. Light and dark are designed together:
/// dark is a warm near-black paper, not an inverted light, and its mood colors are a little calmer so
/// a full year of pixels does not glow.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). The AccentColor asset follows it.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The journal page every screen sits on.
    static let paper = Color(light: Hex.paperLight, dark: Hex.paperDark)
    /// One step up from the paper: the halo around the dial's face, sheets, settings rows.
    static let lifted = Color(light: 0xFFFFFF, dark: 0x241F1C)
    static let ink = Color(light: 0x2A2320, dark: 0xF3ECE5)
    /// A step darker than the design doc's #7A6F68 so captions keep 4.5:1 on the paper and close to it
    /// under the strongest mood wash.
    static let secondary = Color(light: 0x6F645D, dark: 0xADA299)
    /// Small labels around drawings (month letters, chart axes): at least 4:1 on the paper.
    static let muted = Color(light: 0x82776F, dark: 0x958A81)
    /// Dark needs a stronger hairline to read on the near-black paper.
    static let hairline = Color(light: 0x2A2320, dark: 0xF3ECE5, lightAlpha: 0.1, darkAlpha: 0.15)
    /// Days that were not written: a quiet square in the year grid.
    static let emptyDay = Color(light: 0x2A2320, dark: 0xF3ECE5, lightAlpha: 0.08, darkAlpha: 0.11)
    /// Erasing data: a brick red that keeps 4.5:1 on both papers. Only on destructive rows.
    static let danger = Color(light: 0xA63D2C, dark: 0xE8907F)

    /// The streak plant.
    static let leaf = Color(light: 0x6E9B6A, dark: 0x86AE80)
    static let leafShade = Color(light: 0x557D52, dark: 0x6C9467)
    static let pot = Color(light: 0xD9C6B4, dark: 0x5A4A42)
    static let potRim = Color(light: 0xC8B3A0, dark: 0x4E3F38)
    static let soil = Color(light: 0x8F7663, dark: 0x3B2F2A)

    /// Opacities and scales used by controls and surfaces.
    enum Opacity {
        static let pressed = 0.8
        static let pressedScale: CGFloat = 0.98
        static let disabled = 0.3
        /// A picked tag's fill and edge in its mood colour.
        static let chipFill = 0.16
        static let chipEdge = 0.7
        /// The faintly lifted writing patch, reply chips and an unchosen plan.
        static let writing = 0.7
        static let idlePlan = 0.4
        /// The soft band under the dial's colour track and the ring around the face.
        static let dialUnderlay = 0.85
        static let halo = 0.92
        static let stepDot = 0.9
        /// A mood with no days in the mix.
        static let emptyBar = 0.25
        /// The secondary button's outline.
        static let outline = 0.2
        /// The five faint mood bands behind the mood line.
        static let band = 0.09
    }

    /// Paper, wide margins and soft serif headings. All spacing is on an 8 pt grid with 4 pt steps.
    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let page: CGFloat = 48
        /// Left and right margin for all screen content.
        static let gutter: CGFloat = 20
    }

    enum Radius {
        /// Buttons and the note field: soft, never a pill.
        static let control: CGFloat = 14
        static let chip: CGFloat = 12
        static let sheet: CGFloat = 28
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        static let primaryButton: CGFloat = 54
        /// The largest text size inside controls with a fixed height (the primary button, the links row).
        static let fixedControlType = DynamicTypeSize.accessibility2
        /// Apple's minimum tap area, and the height of the links row under the primary button.
        static let tapTarget: CGFloat = 44
        static let hairline: CGFloat = 1
        static let smallFace: CGFloat = 40
        static let tinyFace: CGFloat = 24
        static let plant: CGFloat = 76
        static let progressHeight: CGFloat = 3
        static let selectedStroke: CGFloat = 1.5
        static let streakBar: CGFloat = 6
        static let mixBar: CGFloat = 10
        /// A day painted in its mood: beside a journal entry, a blank day, and in the week strip.
        static let dab: CGFloat = 44
        static let weekDab: CGFloat = 32
        /// The pooled edge of a watercolour dab, and the dashes of a blank one.
        static let dabEdge: CGFloat = 1.2
        static let dabDash: [CGFloat] = [3, 3]
        /// The small ink dot under today in the week strip.
        static let todayDot: CGFloat = 4
        /// A month's mood strip in the Journal, and a tag's frequency bar in Trends.
        static let monthStrip: CGFloat = 6
        static let tagBar: CGFloat = 4
        /// The symbol column of a Settings row, scaled with Dynamic Type.
        static let settingsSymbol: CGFloat = 28
        static let noteMinLines = 4
        /// The note's character count appears once this close to the limit.
        static let noteCountFrom = 200
        /// Width of a mood word and of a count in the mix rows, scaled with Dynamic Type.
        static let mixLabel: CGFloat = 52
        static let mixCount: CGFloat = 28
    }

    /// Newsreader carries the journal's voice: headings, mood words, the person's own words.
    /// Controls, labels and numbers in rows stay in SF so the chrome is quiet.
    enum Typeface {
        /// Screen titles: Today's question, Journal, Trends, Settings.
        static let page = Font.custom(FontName.medium, size: 36, relativeTo: .largeTitle)
        static let display = Font.custom(FontName.medium, size: 40, relativeTo: .largeTitle)
        static let title = Font.custom(FontName.medium, size: 30, relativeTo: .title)
        static let heading = Font.custom(FontName.medium, size: 22, relativeTo: .title2)
        /// Section headings on every page, and the day number on a journal entry's dab.
        static let section = Font.custom(FontName.medium, size: 20, relativeTo: .title3)
        /// The day number inside a week-strip dab.
        static let dayNumber = Font.custom(FontName.medium, size: 15, relativeTo: .subheadline)
        static let journal = Font.custom(FontName.regular, size: 19, relativeTo: .body)
        static let journalSmall = Font.custom(FontName.regular, size: 17, relativeTo: .body)
        /// Prompts and answered onboarding lines: the journal asking, not the person writing.
        static let prompt = Font.custom(FontName.italic, size: 19, relativeTo: .body)
        static let promptSmall = Font.custom(FontName.italic, size: 16, relativeTo: .callout)
        static let stat = Font.custom(FontName.medium, size: 36, relativeTo: .title)

        static let body = Font.system(.body)
        static let label = Font.system(.subheadline, weight: .medium)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let headline = Font.system(.headline)
    }

    /// PostScript names of the bundled Newsreader files.
    enum FontName {
        static let regular = "Newsreader-Regular"
        static let italic = "Newsreader-Italic"
        static let medium = "Newsreader-Medium"
    }

    /// Raw values the mood colors and washes are mixed from. Views never use these directly.
    enum Hex {
        static let paperLight: UInt32 = 0xFBF7F2
        static let paperDark: UInt32 = 0x1A1614
        /// Awful, low, okay, good, great.
        static let moodLight: [UInt32] = [0x5B6CC8, 0x7FA7D9, 0xA9A28C, 0xE9A54B, 0xE2685A]
        static let moodDark: [UInt32] = [0x6E7CC6, 0x86A8D1, 0xA8A392, 0xE2AE66, 0xDD8074]
        /// Mixed into a mood color for a face's eyes and mouth.
        static let shade: UInt32 = 0x1E1512
        /// How much of the mood color the paper takes on when a screen is washed.
        static let washLight = 0.17
        static let washDark = 0.2
        static let faceInk = 0.55
        /// A watercolour dab: a translucent fill with a stronger pooled edge, like pigment drying.
        static let dabLight = 0.4
        static let dabDark = 0.5
        static let dabEdgeLight = 0.85
        static let dabEdgeDark = 0.9
    }
}
