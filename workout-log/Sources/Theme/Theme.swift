import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. A game-like gym at night:
/// violet-black floors, cards one step lighter, a coral-orange raised button with a darker lip, and
/// mint for whatever is selected. Dark is designed first; light keeps the same roles on warm paper.
enum Theme {
    /// Coral orange, set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK): the raised button,
    /// progress bars, the current plan node.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// The darker bottom lip under a raised button.
    static let accentLip = Color(light: 0xA83C10, dark: 0xC4511E)
    /// Text and marks on an accent fill: near-black in both modes (white on coral is under 4.5:1).
    static let onAccent = Color(light: 0x1C120D, dark: 0x1C120D)
    static let background = Color(light: 0xF6F3EE, dark: 0x14121B)
    /// Cards, option rows and panels.
    static let surface = Color(light: 0xFFFFFF, dark: 0x211E2B)
    /// Fields, chips, tracks and the inside of a card: one step above the surface.
    static let raised = Color(light: 0xECE8E1, dark: 0x2C2838)
    /// Hairline borders around cards and between rows.
    static let hairline = Color(light: 0xDED9D0, dark: 0x363143)
    static let ink = Color(light: 0x1C1923, dark: 0xF7F5FB)
    static let muted = Color(light: 0x6C6676, dark: 0x9D97AB)
    /// The selected option's border and label: mint.
    static let select = Color(light: 0x13957D, dark: 0x5FD8BE)
    /// Under a selected option.
    static let selectTint = select.opacity(Opacity.tint)
    /// A checked set's row and completed quests.
    static let success = Color(light: 0x2E9E58, dark: 0x45C871)
    static let successTint = success.opacity(Opacity.tint)
    /// A checked set: the whole row goes a deep green, strong enough to read at a glance mid-set.
    static let successRow = success.opacity(Opacity.row)
    /// Coins, stars and the streak's warm side.
    static let gold = Color(light: 0xC98A00, dark: 0xF8C94A)
    /// The two lowest rank tiers. Stone is a warm sandstone grey, set apart from silver's cool grey and
    /// light enough to read on the dark hero; bronze is its own copper, not gold.
    static let stone = Color(light: 0x857A6C, dark: 0x9C9282)
    static let bronze = Color(light: 0xA9622D, dark: 0xD98C52)
    /// Personal records only: the PR badge, record weights.
    static let record = Color(light: 0xD13438, dark: 0xF0555A)
    static let onRecord = Color(light: 0xFFFFFF, dark: 0x1C120D)
    static let danger = Color(light: 0xD13438, dark: 0xF0555A)
    /// A checked set's row, a selected chip or plan: accent at low strength.
    static let accentTint = accent.opacity(Opacity.tint)
    /// Past weeks on the volume chart.
    static let chartQuiet = Color(light: 0xD3CEC5, dark: 0x3B3648)
    /// A planned set block not done yet and dashed add rows.
    static let blockQuiet = Color(light: 0xB9B3A8, dark: 0x4D475C)
    /// The track under a bar or ring.
    static let track = Color(light: 0xE6E1D9, dark: 0x312C3E)
    /// The body map: muscles that have no data yet, the body under them, and the parts that are no muscle.
    static let bodyBase = Color(light: 0xE3DDD3, dark: 0x4E4766)
    static let bodyOutline = Color(light: 0xB9B1A4, dark: 0x2B2639)
    static let bodySkin = Color(light: 0xF0EBE3, dark: 0x635A7F)
    static let bodyHair = Color(light: 0x9A9183, dark: 0x3A3450)
    /// The slats of the roller shutter, from their lit edge to their shaded one.
    static let shutterLight = Color(light: 0x54407F, dark: 0x54407F)
    static let shutterDark = Color(light: 0x32245A, dark: 0x32245A)
    /// The light from above on the onboarding floor.
    static let spotlight = Color(light: 0xFFFFFF, dark: 0x33284F)
    /// Macro colours on Nutrition.
    static let protein = Color(light: 0xD4486A, dark: 0xF0708E)
    static let carbs = Color(light: 0x2F8FD0, dark: 0x5FB4EE)
    static let fat = Color(light: 0xC98A00, dark: 0xF8C94A)
    /// Full-bleed celebration and paywall backdrop: deep violet into the floor.
    static let heroTop = Color(light: 0x3B2A6B, dark: 0x3B2A6B)
    static let heroBottom = Color(light: 0x14121B, dark: 0x14121B)
    /// Text on the hero backdrop, which is dark in both modes.
    /// Lilac on the violet backdrop: the duration tile and Pro touches.
    static let heroLilac = Color(light: 0x9A7CF0, dark: 0xA990F5)
    static let onHero = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    static let onHeroMuted = Color(light: 0xC9C2DC, dark: 0xC9C2DC)

    enum Spacing {
        /// Vertical padding inside the small badges (PR, Save 77%) and between a title and its detail line.
        static let hair: CGFloat = 2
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
        /// Tables, fields and small panels.
        static let table: CGFloat = 12
        /// Cards and option rows.
        static let card: CGFloat = 16
        /// Raised buttons and option rows.
        static let button: CGFloat = 12
        /// Big hero cards (quest, plan, paywall plan).
        static let hero: CGFloat = 22
        /// Badges and the check inside a cell.
        static let small: CGFloat = 4
        /// A set block's corner, at most half its width.
        static let block: CGFloat = 1.5
    }

    enum Size {
        /// Height of the primary button. Never changes between screens.
        /// A 47 pt face on a 5 pt lip.
        static let primaryButton: CGFloat = 52
        /// The fixed row under the primary button (paywall links; empty on onboarding).
        static let linksRow: CGFloat = 44
        static let tapTarget: CGFloat = 44
        /// A table row's minimum height.
        static let row: CGFloat = 52
        /// The set-number column; the PR badge takes the same slot.
        static let setColumn: CGFloat = 40
        /// The check cell: a full 44 pt target.
        static let checkColumn: CGFloat = 44
        /// − and + inside a stepper: 28 × 44 so a weight like 102.5 fits on a 375 pt phone.
        static let stepButton: CGFloat = 28
        /// Reps are two figures; the rest of the row goes to the weight ("154.3").
        static let repsField: CGFloat = 92
        static let fieldHeight: CGFloat = 44
        /// Points of sideways drag per step when scrubbing a field.
        static let scrubStep: CGFloat = 14
        /// The darker lip under a raised button; pressing sinks the face by this much.
        static let buttonLip: CGFloat = 5
        /// A progress bar inside a card.
        static let progressBar: CGFloat = 8
        /// The onboarding chapter bar: a fat capsule with a glossy stripe.
        static let questBar: CGFloat = 16
        /// The heavier bottom edge that makes an option row read as a raised tile.
        static let tileLip: CGFloat = 3
        /// Mascot beside a speech bubble on question pages.
        static let mascotSmall: CGFloat = 80
        /// Mascot alone on an info page.
        static let mascotLarge: CGFloat = 220
        /// The most of a page's height that Kip or a chart may take.
        static let mascotShare = 0.37
        static let chartShare = 0.28
        /// A rank crest in a row, and as the hero of a card.
        static let rankSmall: CGFloat = 36
        static let rankLarge: CGFloat = 120
        /// Header avatar, coin and flame.
        static let headerAvatar: CGFloat = 44
        static let headerIcon: CGFloat = 26
        static let xpBar: CGFloat = 10
        /// An option card's leading icon slot.
        static let optionIcon: CGFloat = 32
        static let optionRow: CGFloat = 56
        /// A close-up of one muscle in a row.
        static let muscleTile: CGFloat = 44
        /// Body map height on a card.
        static let bodyMap: CGFloat = 240
        /// Rings: calories hero and the small macro rings.
        static let ringLarge: CGFloat = 180
        static let ringSmall: CGFloat = 64
        static let ringStroke: CGFloat = 14
        static let ringStrokeSmall: CGFloat = 7
        /// Selection border width.
        static let selectBorder: CGFloat = 2
        /// The thin bars: the rest clock, a quest row, the sets done.
        static let xxsBar: CGFloat = 4
        static let restDockMaxWidth: CGFloat = 560
        static let chart: CGFloat = 176
        static let emptyMark: CGFloat = 88
        static let iconCell: CGFloat = 28
        /// Set blocks under a routine or session row: one block per set.
        static let blockHeight: CGFloat = 10
        static let blockWidth: CGFloat = 6
        static let blockGap: CGFloat = 2
        /// Space between one exercise's blocks and the next.
        static let blockGroupGap: CGFloat = 6
        /// The top-set trend beside a record.
        static let sparkWidth: CGFloat = 56
        static let sparkHeight: CGFloat = 24
        static let sparkDot: CGFloat = 5
        /// The trend draws at most this many sessions.
        static let sparkSessions = 8
        static let swatch: CGFloat = 12
        /// The label column of the pace slider.
        static let planLabel: CGFloat = 64
        static let chip: CGFloat = 64
        /// Swipe the rest dock down this far to skip the rest.
        static let dockDismiss: CGFloat = 60
        /// The editor's sets stepper takes this share of the row.
        static let setsStepperShare: CGFloat = 0.4
        /// Bar width as a share of each week's slot on the volume chart.
        static let barShare: CGFloat = 0.56
        /// Point sizes on the top-set line: the latest session and the rest.
        static let chartPointLatest: CGFloat = 90
        static let chartPoint: CGFloat = 30
    }

    enum Opacity {
        static let pressed: Double = 0.7
        static let disabled: Double = 0.4
        /// A checked set's numbers sit back a little.
        static let done: Double = 0.6
        /// A colour at low strength under a selected row or a checked set.
        static let tint: Double = 0.18
        /// The light stripe across a glossy bar or button face.
        static let gloss: Double = 0.35
        /// A filled state row, stronger than a tint.
        static let row: Double = 0.34
    }

    /// How far a one-line number or label may shrink before it would wrap or clip.
    enum Fit {
        /// Hero numbers and stat values.
        static let number: CGFloat = 0.5
        /// The number inside a set-table field.
        static let field: CGFloat = 0.6
        /// Column labels and the paywall links row.
        static let label: CGFloat = 0.7
        /// Button titles.
        static let button: CGFloat = 0.75
        /// Chip titles and plan-table values.
        static let chip: CGFloat = 0.8
    }

    enum Line {
        static let hairline: CGFloat = 1
        static let chart: CGFloat = 2.5
        static let dash: [CGFloat] = [4, 4]
        /// The top-set trend's line.
        static let spark: CGFloat = 1.5
    }

    /// SF Symbol weights, on text styles so the glyphs scale with Dynamic Type next to their labels.
    enum Icon {
        /// Disclosure chevrons at the end of a row.
        static let chevron = Font.footnote.weight(.semibold)
        /// Small glyphs inside a cell: play, remove, the plan check.
        static let cell = Font.footnote.weight(.bold)
        /// The − and + of a stepper and the plan-table check.
        static let step = Font.caption.weight(.bold)
        /// The set check, the one glyph that should read from arm's length.
        static let check = Font.body.weight(.bold)
        /// Back, options and other bar glyphs.
        static let bar = Font.body.weight(.semibold)
        /// Leading glyphs of settings and benefit rows.
        static let row = Font.body
        /// The add button beside a screen title.
        static let large = Font.title3.weight(.semibold)
    }

    /// SF Pro Rounded throughout: heavy for numbers and titles, like a game scoreboard.
    enum Typeface {
        /// Scoreboard numbers: the rest clock, a ruler's value, the calories left.
        static let numeral = Font.system(size: 64, weight: .heavy, design: .rounded).monospacedDigit()
        /// Second-level numbers: stat cards, prices.
        static let numeralMedium = Font.system(.title, design: .rounded, weight: .heavy).monospacedDigit()
        /// Numbers in rows: set numbers, prices, row values.
        static let numeralSmall = Font.system(.title3, design: .rounded, weight: .bold).monospacedDigit()
        /// The number inside a set-table field.
        static let stepper = Font.system(.title3, design: .rounded, weight: .bold).monospacedDigit()
        /// Tab screens' titles ("Getting Started", "Recovery Zone").
        static let masthead = Font.system(.largeTitle, design: .rounded, weight: .heavy)
        /// Pushed screens' titles.
        static let display = Font.system(.title, design: .rounded, weight: .heavy)
        /// Onboarding, paywall and sheet titles.
        static let title = Font.system(.title2, design: .rounded, weight: .heavy)
        /// Card titles, exercise and routine names.
        static let heading = Font.system(.headline, design: .rounded, weight: .bold)
        /// Raised button titles, uppercase in use.
        static let button = Font.system(.headline, design: .rounded, weight: .heavy)
        static let body = Font.system(.body, design: .rounded)
        static let label = Font.system(.subheadline, design: .rounded, weight: .semibold)
        static let caption = Font.system(.footnote, design: .rounded, weight: .medium)
        /// Column labels of a table and section headers.
        static let column = Font.system(.footnote, design: .rounded, weight: .bold)
        /// The PR badge and small pills.
        static let badge = Font.system(.caption, design: .rounded, weight: .heavy)
        /// Chart axis labels.
        static let axis = Font.system(.caption2, design: .rounded, weight: .medium)
        /// The mascot's speech bubble.
        static let bubble = Font.system(.body, design: .rounded, weight: .medium)
        /// Huge splash words ("WELCOME TO PRO").
        static let splash = Font.system(size: 44, weight: .black, design: .rounded)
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
