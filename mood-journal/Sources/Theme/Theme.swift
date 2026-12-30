import SwiftUI

/// The only place colors, spacing, radii and type are defined. Warm cream paper with white cards in
/// light; a plum-black with lifted plum cards in dark. Coral is the one action colour, plum marks a
/// selection, and four soft tints colour the journal prompts.
enum Theme {
    /// Set in `Config/App.xcconfig` (ACCENT_LIGHT, ACCENT_DARK). Primary buttons and links.
    static let accent = Color(light: AppConfig.accentLight, dark: AppConfig.accentDark)
    /// Text and icons on the accent: white on coral in light, plum-black on the lighter coral in dark.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0x1E1418)
    static let paper = Color(light: 0xFBF6F1, dark: 0x17131A)
    static let card = Color(light: 0xFFFFFF, dark: 0x241E28)
    /// Unselected chips, fields and quiet fills.
    static let fill = Color(light: 0xF3ECE6, dark: 0x302836)
    static let ink = Color(light: 0x2B2230, dark: 0xF4EEF2)
    static let secondary = Color(light: 0x6B5F70, dark: 0xB6ABB9)
    static let hairline = Color(light: 0x2B2230, dark: 0xF4EEF2, lightAlpha: 0.08, darkAlpha: 0.14)
    /// Selected chips, the selected answer, the active day.
    static let plum = Color(light: 0x6B4E9B, dark: 0xBBA5E6)
    static let onPlum = Color(light: 0xFFFFFF, dark: 0x17131A)
    static let plumTint = Color(light: 0xEEE7F7, dark: 0x352C44)
    static let danger = Color(light: 0xB83A28, dark: 0xF0907E)
    static let success = Color(light: 0x3F8A5C, dark: 0x7CC79A)
    static let flame = Color(light: 0xE0662F, dark: 0xF2884F)
    static let gold = Color(light: 0xE8A53A, dark: 0xF2BE5E)
    static let onGold = Color(light: 0x2B2230, dark: 0x17131A)
    static let shadow = Color.black.opacity(0.06)

    /// Shadows for `.background(fill.shadow(...), in: shape)`. Never put one on a view with content.
    enum Shadow {
        static let control = ShadowStyle.drop(color: Theme.shadow, radius: 6, y: 2)
        static let card = ShadowStyle.drop(color: Theme.shadow, radius: 10, y: 4)
        static let raised = ShadowStyle.drop(color: Theme.shadow, radius: 16, y: 6)
        static let toast = ShadowStyle.drop(color: .black.opacity(0.16), radius: 12, y: 4)
        static let dialog = ShadowStyle.drop(color: .black.opacity(0.18), radius: 24, y: 10)
    }
    /// The dark translucent toast and its text.
    static let toast = Color(light: 0x2B2230, dark: 0x4A4052, lightAlpha: 0.78, darkAlpha: 0.9)
    static let toastInk = Color.white

    /// The four journal prompt colours, used for their cards and icons.
    enum Tint {
        static let sun = Color(light: 0xFFF0CC, dark: 0x3A3120)
        static let sunInk = Color(light: 0xA86A0C, dark: 0xF2C66B)
        static let rose = Color(light: 0xFCE2E8, dark: 0x3C2630)
        static let roseInk = Color(light: 0xB23E62, dark: 0xF19AB5)
        static let sky = Color(light: 0xE1EFFA, dark: 0x1F2D3A)
        static let skyInk = Color(light: 0x2F6E9E, dark: 0x8FC3EA)
        static let sage = Color(light: 0xE2F1E8, dark: 0x1F3128)
        static let sageInk = Color(light: 0x357052, dark: 0x8ACFA6)
    }

    /// The breathing water and the tide between screens. `dusk` is the start of a session, `dawn` its end.
    enum Tide {
        static let skyTop = (dusk: Color(light: 0xD5CDF0, dark: 0x1A1730), dawn: Color(light: 0xFFEBD6, dark: 0x3F2F52))
        static let skyMiddle = (dusk: Color(light: 0xE6DBF3, dark: 0x282142), dawn: Color(light: 0xFFDDC9, dark: 0x6A4258))
        static let skyLow = (dusk: Color(light: 0xF5DDE0, dark: 0x3A2C52), dawn: Color(light: 0xFFE3A6, dark: 0xA9634F))
        static let waterTop = (dusk: Color(light: 0xB4C9F0, dark: 0x2F4A78), dawn: Color(light: 0xA9D8E6, dark: 0x3F6E8C))
        static let waterDeep = (dusk: Color(light: 0x7C97D6, dark: 0x141F3B), dawn: Color(light: 0x68AFCB, dark: 0x1B3B54))
        static let sun = Color(light: 0xFFD27A, dark: 0xF7B567)
        static let light = Color(light: 0xFFFFFF, dark: 0xFFE9CF)
        static let curtainBack = Color(light: 0xC9DDF5, dark: 0x2B3F63)
        static let curtainMiddle = Color(light: 0xD9CDF0, dark: 0x3A2F56)
        static let curtainFront = Color(light: 0xFBE3D8, dark: 0x4B3350)
    }

    /// The five mood colours, awful to great, for charts and pixels.
    static let moods: [Color] = [
        Color(light: 0x6C6FC4, dark: 0x8A8DDA),
        Color(light: 0x7FA8D6, dark: 0x8DB3DD),
        Color(light: 0xB7AC93, dark: 0xB4AA95),
        Color(light: 0xF0B04E, dark: 0xF0BC68),
        Color(light: 0xE8735C, dark: 0xF08A72),
    ]

    enum Opacity {
        static let pressed = 0.85
        static let pressedScale: CGFloat = 0.97
        static let disabled = 0.35
        static let scrim = 0.35
    }

    /// 8 pt grid with 4 pt steps.
    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let section: CGFloat = 32
        static let page: CGFloat = 48
        static let gutter: CGFloat = 20
    }

    enum Radius {
        static let card: CGFloat = 20
        static let control: CGFloat = 16
        static let small: CGFloat = 12
        static let sheet: CGFloat = 28
    }

    enum Size {
        static let primaryButton: CGFloat = 56
        static let fixedControlType = DynamicTypeSize.accessibility2
        /// One-line headers, and symbols inside a circle of a fixed size.
        static let headerType = DynamicTypeSize.accessibility1
        static let circleSymbolType = DynamicTypeSize.xxLarge
        /// Onboarding and the paywall: pages with a pinned button, where larger text would push words out.
        static let pinnedPageType = DynamicTypeSize.accessibility1
        /// Pages that do not scroll, and small print under a pinned button.
        static let fixedPageType = DynamicTypeSize.xLarge
        static let tapTarget: CGFloat = 44
        static let hairline: CGFloat = 1
        static let icon: CGFloat = 40
        static let smallIcon: CGFloat = 32
        static let dot: CGFloat = 7
        static let dayCircle: CGFloat = 34
        /// The week strip's progress ring stroke and the dot above today.
        static let ringStroke: CGFloat = 3
        static let todayDot: CGFloat = 6
        /// Routine rows: their height and the tinted icon tile.
        static let taskRow: CGFloat = 66
        static let taskIcon: CGFloat = 34
        /// The Add Task capsule on Home, and the sun behind "Your Routine".
        static let pill: CGFloat = 34
        /// Home's bell and streak buttons.
        static let headerPill = CGSize(width: 48, height: 34)
        /// Home's test tiles and quiz cards.
        static let testTile = CGSize(width: 138, height: 176)
        static let quizCard: CGFloat = 168
        static let quizArt: CGFloat = 120
        /// The wide breathing card on Home.
        static let breatheCard = CGSize(width: 290, height: 168)
        /// Tests: the hero art, the search field, shelf cards and the detail art.
        static let featuredArt: CGFloat = 230
        static let searchField: CGFloat = 38
        static let shelfCard = CGSize(width: 150, height: 128)
        static let detailArt: CGFloat = 220
        /// The test runner: progress track, back circle and written-answer rows.
        static let progressTrack: CGFloat = 9
        static let backCircle: CGFloat = 55
        static let choiceRow: CGFloat = 64
        /// The streak screen's flame (first, and as it fades) and the cheering Pip that takes its place.
        static let streakFlame: CGFloat = 150
        static let streakFlameSmall: CGFloat = 80
        static let streakPip: CGFloat = 200
        /// Where Home's flame is on the screen: the streak page opens out of it and closes into it.
        static let streakPill = UnitPoint(x: 0.88, y: 0.11)
        /// Profile's stacked "Edit profile" button.
        static let editButton = CGSize(width: 118, height: 46)
        /// The task sheet's day chips and its round minus and plus.
        static let dayChip: CGFloat = 30
        static let stepCircle: CGFloat = 28
        /// Stats: the distribution circle, Joy/Down bars and their empty area.
        static let distributionCircle: CGFloat = 200
        static let joyDownBar: CGFloat = 20
        static let joyDownMin: CGFloat = 46
        static let joyDownList: CGFloat = 160
        /// The clay sun beside "Add Task" in Home's routine header.
        static let routineArtInline: CGFloat = 44
        static let avatar: CGFloat = 96
        /// The mood card's large face, and the five faces to pick from.
        static let moodFace: CGFloat = 132
        static let moodPick: CGFloat = 54
        /// Pip on the lock screen and the privacy cover.
        static let lockPip: CGFloat = 120
        /// The breathing scene: Pip's size, and the room kept for the words above the highest water, for the
        /// button under the lowest, and for the choices before a session.
        static let tidePip: ClosedRange<CGFloat> = 130...220
        static let tideWords: CGFloat = 240
        static let tideFloor: CGFloat = 170
        static let tideControls: CGFloat = 330
        static let breathDrop: CGFloat = 8
        /// Pip and the plant on Growth, and the part of the picture that the first stages fill.
        static let plant: CGFloat = 230
        static let plantLow: CGFloat = 136
        /// The share of the room above the button that the welcome scene fills.
        static let welcomeShare: CGFloat = 0.63
        static let photo: CGFloat = 210
        static let dateSheet: CGFloat = 420
        /// The centred confirm card and its button row.
        static let dialogWidth: CGFloat = 290
        static let dialogButton: CGFloat = 56
        static let toast: CGFloat = 52
        /// The drawn circle of a header button; its tap area stays `tapTarget`.
        static let headerButton: CGFloat = 38
        /// The onboarding's main button stands this far in from each edge.
        static let onboardingButtonInset: CGFloat = 40
        /// The soft clouds along the bottom of onboarding and the paywall.
        static let cloudFooter: CGFloat = 130
        /// Onboarding option rows (age) and the narrow column they sit in.
        static let optionRow: CGFloat = 58
        static let narrowColumn: CGFloat = 300
        static let radio: CGFloat = 24
        static let avatarBadge: CGFloat = 26
        /// The onboarding swipe card, its art, and the thumbs under it.
        static let swipeCard: CGFloat = 290
        static let swipeArt: CGFloat = 196
        static let swipeArtLow: CGFloat = 96
        static let thumbButton: CGFloat = 60
        /// A filled capsule text field (name).
        static let field: CGFloat = 50
        /// The True and False answers on the onboarding sample quiz.
        static let answerButton = CGSize(width: 64, height: 46)
        /// Small illustrations above onboarding titles (calendar, bell).
        static let spot: CGFloat = 96
        static let guideCard: CGFloat = 168
        /// The notification warm-up: Pip reaching up to "Choose it!".
        static let pointerPip: CGFloat = 130
        static let paywallArt: CGFloat = 230
        static let paywallArtLow: CGFloat = 104
        /// What the paywall says, without its picture: the picture gets the rest of the height.
        static let paywallWords: CGFloat = 270
        /// The ring around the bell or check on the trial-reminder cards.
        static let ring: CGFloat = 104
        static let feedFace: CGFloat = 88
        static let likertLarge: CGFloat = 66
        static let likertMid: CGFloat = 56
        static let likertStroke: CGFloat = 6
        static let likertSmall: CGFloat = 46
        static let passcodeDot: CGFloat = 16
        static let keypadKey: CGFloat = 76
        static let pixel: CGFloat = 8
        /// The centred picker card ("How do you feel?"): its height and its inset from the screen edges.
        static let floatingCardHeight: CGFloat = 460
        static let floatingCardInset: CGFloat = 40
        /// The POSITIVE / NEGATIVE switch.
        static let segment: CGFloat = 30
        static let segmentWidth: CGFloat = 260
        /// The round "+" on mood-card blocks.
        static let addCircle: CGFloat = 46
        /// The mood slider's track, stop dots and thumb.
        static let track: CGFloat = 4
        static let stopDot: CGFloat = 7
        static let thumb: CGFloat = 20
        /// Activity circles in the picker, the mood card and the feed.
        static let activity: CGFloat = 44
        static let activitySmall: CGFloat = 28
        /// The landscape journal prompt cards.
        static let promptWidth: CGFloat = 204
        static let promptHeight: CGFloat = 104
        static let promptIcon: CGFloat = 26
        /// The filled round arrows in the guided journal's bar.
        static let arrowButton: CGFloat = 32
    }

    /// Newsreader gives headings their warmth; everything you tap or read in rows is SF.
    enum Typeface {
        /// One or two words alone on a scene.
        static let hero = Font.custom(FontName.medium, size: 38, relativeTo: .largeTitle)
        static let title = Font.custom(FontName.medium, size: 28, relativeTo: .title)
        static let heading = Font.custom(FontName.medium, size: 22, relativeTo: .title2)
        static let section = Font.custom(FontName.medium, size: 20, relativeTo: .title3)

        static let body = Font.system(.body)
        static let headline = Font.system(.headline)
        static let label = Font.system(.subheadline, weight: .semibold)
        static let subheadline = Font.system(.subheadline)
        static let callout = Font.system(.callout)
        static let caption = Font.system(.footnote)
        static let captionBold = Font.system(.footnote, weight: .semibold)
        static let tiny = Font.system(.caption2, weight: .semibold)
    }

    enum FontName {
        static let medium = "Newsreader-Medium"
    }
}
