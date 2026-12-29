import SwiftUI

/// The only place colors, spacing, radii, sizes and type are defined. A storybook bakery: peach and
/// lilac sky by day, a plum night sky after dark, cream cards with thick plum ink in both.
enum Theme {
    /// Coral: the primary call to action and the selected plan. Set in `Config/App.xcconfig`.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)

    /// The sky behind everything: top and bottom of the gradient.
    static let skyTop = Color(light: 0xF9DCCB, dark: 0x2B1E3D)
    static let skyBottom = Color(light: 0xE6D6F2, dark: 0x3E2A4F)
    /// Text set straight on the sky (story lines, the countdown).
    static let onSky = Color(light: 0x3B2340, dark: 0xFBF1DC)
    static let onSkySecondary = Color(light: 0x6E5470, dark: 0xD9C8D6)

    /// Plum ink: every outline, and text on cream. The same in both appearances, like printed ink.
    static let ink = Color(light: 0x3B2340, dark: 0x3B2340)
    static let inkSoft = Color(light: 0x6E5470, dark: 0x6E5470)
    /// Cream: cards, buttons, pills. Cards stay cream at night so the ink still reads.
    static let cream = Color(light: 0xFBF1DC, dark: 0xF4E6CC)
    /// A deeper cream for wells inside cards (fields, rows, tiles).
    /// The near-white of a form field on cream or on the sky.
    static let paper = Color(light: 0xFFFDF7, dark: 0xFFFBF2)
    static let creamDeep = Color(light: 0xF1E0BE, dark: 0xE8D4B0)
    static let coral = Color(light: 0xE0675F, dark: 0xE0675F)
    static let sage = Color(light: 0x8FAE86, dark: 0x8FAE86)
    static let honey = Color(light: 0xE9A84C, dark: 0xE9A84C)
    static let onColor = Color(light: 0xFFFBF2, dark: 0xFFFBF2)
    /// The room while a session runs: dimmed, so the countdown is all that is left.
    static let focusTint = Color(light: 0x2A1C40, lightOpacity: 0.9, dark: 0x120B1A, darkOpacity: 0.72)
    /// Behind a card.
    static let scrim = Color(light: 0x2B1E3D, lightOpacity: 0.38, dark: 0x000000, darkOpacity: 0.5)
    /// The shop's wallpaper: a warm strawberry pink with a faint pattern.
    static let shopBackground = Color(light: 0xF6C9C4, dark: 0x4A2A44)
    static let shopPattern = Color(light: 0xE9A9A3, dark: 0x5C3555)
    /// The cutting board behind every card's recipe sheet: warm honey wood.
    static let board = Color(light: 0xDDA66C, dark: 0xC7915C)
    /// The speech bubble: soft cream, no outline, so it reads as the pet talking, not a button.
    static let bubble = Color(light: 0xFFF8EC, lightOpacity: 0.88, dark: 0xF4E6CC, darkOpacity: 0.9)
    /// Lamplight and the oven's warmth while the room is dark.
    static let glow = Color(light: 0xFFC46B, dark: 0xFFC46B)
    static let star = Color(light: 0xFFF3D6, dark: 0xFFF3D6)
    /// Small controls set on the night: dark glass when off, text in `onColor`.
    static let nightVeil = Color(light: 0x3E2C58, lightOpacity: 0.86, dark: 0x2E1F42, darkOpacity: 0.86)
    static let nightLine = Color(light: 0xFFFBF2, lightOpacity: 0.3, dark: 0xFFFBF2, darkOpacity: 0.28)
    /// One colour per tag, in the order of the list.
    static let tags = [
        coral, honey, sage,
        Color(light: 0x9C86C4, dark: 0x9C86C4), Color(light: 0x6FA3C7, dark: 0x6FA3C7),
        Color(light: 0xD98BA6, dark: 0xD98BA6), Color(light: 0xA5744F, dark: 0xA5744F), Color(light: 0x5F9E97, dark: 0x5F9E97),
    ]
    static let markerFill = Color(light: 0xFBF1DC, lightOpacity: 0.92, dark: 0xF4E6CC, darkOpacity: 0.92)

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
        /// The strip of wood showing around a card's recipe sheet.
        static let boardRim: CGFloat = 10
    }

    enum Stroke {
        /// Every outline: buttons, cards, pills.
        static let ink: CGFloat = 3
        static let thin: CGFloat = 2
    }

    enum Radius {
        static let button: CGFloat = 16
        static let card: CGFloat = 24
        static let tile: CGFloat = 16
        static let pill: CGFloat = 22
        static let field: CGFloat = 10
        /// The recipe sheet inside a card's board.
        static let sheet: CGFloat = 14
    }

    /// The printed drop edge under buttons and cards: a solid plum offset, no blur.
    enum Edge {
        static let button: CGFloat = 4
        static let card: CGFloat = 6
    }

    enum Opacity {
        static let disabled = 0.45
        static let locked = 0.55
        /// The oven's warmth behind the pet.
        static let warmth = 0.5
        /// The story's cloud while the first batch bakes at night.
        static let nightCloud = 0.25
    }

    enum Press {
        static let scale = 0.97
        static let opacity = 0.9
    }

    enum Size {
        static let hit: CGFloat = 44
        static let button: CGFloat = 56
        static let smallButton: CGFloat = 44
        /// Answer buttons are sized to their words, centred, never full width: at least this wide.
        static let compactButton: CGFloat = 168
        /// A pair of buttons side by side on a card (KEEP / STOP, CANCEL / SAVE).
        static let pairButton: CGFloat = 132
        /// The rolling pin across the top of every card, and the wheat sprig in its corner.
        static let cardPin: CGFloat = 150
        static let cardSprig: CGFloat = 54
        /// The folded corner of a card's recipe sheet.
        static let dogEar: CGFloat = 24
        /// The speech bubble keeps one width, so short and long lines read as the same bubble.
        static let bubble: CGFloat = 250
        static let pill: CGFloat = 44
        static let pillIcon: CGFloat = 28
        /// The least room for the number inside a pill, so 0 and 99 make the same pill.
        static let pillAmount: CGFloat = 32
        static let barIcon: CGFloat = 64
        static let stackIcon: CGFloat = 52
        static let focusBoard: CGFloat = 172
        static let cardMaxWidth: CGFloat = 380
        static let pose: CGFloat = 200
        static let storyPose: CGFloat = 230
        static let storyPoseTyping: CGFloat = 100
        static let storyPoseBigText: CGFloat = 150
        /// A story line wraps at this width, so each sentence breaks into short spoken phrases.
        static let storyLine: CGFloat = 310
        /// The height kept for a step's words: three lines.
        static let storyWords: CGFloat = 92
        /// The line at the top of the story that shows how far it is.
        static let storyLineHeight: CGFloat = 12
        /// How far the story's answer button sits above the home indicator.
        static let storyButtonLift: CGFloat = 56
        static let roomPet: CGFloat = 0.27
        /// The pet in front of the dimmed room while a session runs.
        static let focusPet: CGFloat = 230
        /// The most of the room's height the baking pet may take.
        static let focusPetShare: CGFloat = 0.6
        static let timerDevice: CGFloat = 268
        /// PAUSE and STOP BAKING side by side, each wide enough for one line.
        static let runningPair: CGFloat = 324
        /// The price or status line of a shop tile: one height, so names line up across a row.
        static let wareFooter: CGFloat = 28
        /// The symbol row of a book figure, tall enough for every symbol used.
        static let statSymbol: CGFloat = 26
        /// The pet peeking over the timer device, and how much of it the device hides.
        static let peekingPet: CGFloat = 126
        static let peekingHidden: CGFloat = 42
        static let marker: CGFloat = 44
        static let tileArt: CGFloat = 84
        static let skinArt: CGFloat = 96
        static let planTile: CGFloat = 112
        static let benefitIcon: CGFloat = 36
        static let close: CGFloat = 44
        static let toggle = CGSize(width: 56, height: 32)
        /// "NAME:" and its field together.
        static let nameField: CGFloat = 280
        static let cloud: CGFloat = 280
        /// The room's bottom area keeps one height in every mode, so the room never jumps.
        static let bottomArea: CGFloat = 188
        /// The baking bar under the pet, and the cookie riding its tip.
        static let bakeBar = CGSize(width: 250, height: 14)
        static let bakeCookie: CGFloat = 32
        /// One of the four choices under the timer device.
        static let option: CGFloat = 46
        static let optionsMax: CGFloat = 330
        static let presetWidth: CGFloat = 52
        /// A treat flying from the result card to its pill.
        static let flyingTreat: CGFloat = 34
        /// The tray of pieces in decorate mode.
        static let trayTile: CGFloat = 78
        static let soundTile: CGFloat = 64
        static let slider: CGFloat = 26
        static let chart: CGFloat = 150
        static let tagDot: CGFloat = 12
        /// Toasts sit just under the treat pills, never over them.
        static let toastTop: CGFloat = 60
    }

    enum Typeface {
        /// Where text stops growing. The lettering is large and in capitals to begin with, so past
        /// this words would break apart. Cards, the book, the shop and settings all scroll.
        static let limit = DynamicTypeSize.accessibility1
        /// The room and timer screens are drawn to fit one screen, so their text stops sooner.
        static let sceneLimit = DynamicTypeSize.xxLarge
        /// Grandstander, hand-lettered and always set in capitals, like the story's speech.
        static let hero = Font.custom(FontName.extraBold, size: 40, relativeTo: .largeTitle)
        static let countdown = Font.custom(FontName.extraBold, size: 72, relativeTo: .largeTitle)
        static let title = Font.custom(FontName.extraBold, size: 26, relativeTo: .title)
        static let headline = Font.custom(FontName.extraBold, size: 20, relativeTo: .title3)
        static let speech = Font.custom(FontName.extraBold, size: 22, relativeTo: .title3)
        static let button = Font.custom(FontName.extraBold, size: 20, relativeTo: .headline)
        static let pairButton = Font.custom(FontName.extraBold, size: 15, relativeTo: .subheadline)
        static let body = Font.custom(FontName.semibold, size: 17, relativeTo: .body)
        static let label = Font.custom(FontName.extraBold, size: 15, relativeTo: .subheadline)
        static let caption = Font.custom(FontName.semibold, size: 13, relativeTo: .footnote)
        /// The small aside under a story line, in brackets like a whisper.
        static let aside = Font.custom(FontName.semibold, size: 12, relativeTo: .footnote)
        static let pill = Font.custom(FontName.extraBold, size: 18, relativeTo: .headline)
        static let display = Font.custom(FontName.extraBold, size: 44, relativeTo: .largeTitle)
        /// How far one-line labels may shrink before the largest text sizes clip them.
        static let fit = 0.6
        static let tracking: CGFloat = 0.5
    }

    enum FontName {
        static let semibold = "Grandstander-SemiBold"
        static let extraBold = "Grandstander-ExtraBold"
    }
}
