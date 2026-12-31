import SwiftUI

/// Sizes and timings only the onboarding uses.
extension Theme.Size {
    /// The rays behind a hero mascot or avatar.
    static let rayBurst: CGFloat = 340
    /// The big avatar on the avatar pages.
    static let avatarHero: CGFloat = 260
    /// A tile in the avatar grid.
    static let avatarTile: CGFloat = 148
    /// The Yes / No and Male / Female cards, and the body on the second.
    static let squareCard: CGFloat = 170
    static let sexFigure: CGFloat = 250
    /// The bar that Kip's plates slide onto, as high as its biggest plate.
    static let commitBar: CGFloat = 118
    /// Kip alone on a page.
    static let mascotHero: CGFloat = 250
    /// The pose with the bar overhead is drawn smaller in its frame.
    static let mascotLifting: CGFloat = 310
    /// One row of the age and time wheels.
    static let wheelRow: CGFloat = 52
    static let wheelRows: CGFloat = 5
    /// Ruler ticks: spacing, the short, long and selected tick lengths.
    static let rulerGap: CGFloat = 12
    static let rulerTick: CGFloat = 24
    static let rulerMajor: CGFloat = 44
    static let rulerSelected: CGFloat = 72
    static let rulerWidth: CGFloat = 3
    /// The vertical height ruler's visible length.
    static let rulerTall: CGFloat = 360
    /// A feature-tour art panel and the phone frame on the nutrition pages.
    static let tourArt: CGFloat = 340
    static let phoneWidth: CGFloat = 270
    static let phoneHeight: CGFloat = 360
    /// The 3D thumbnail on an equipment row.
    static let equipmentThumb: CGFloat = 44
    /// Width of a week mark over the pace slider, about the native thumb's, so marks centre on stops.
    static let paceMark: CGFloat = 34
    /// The figure on the plan's workout card.
    static let planFigure: CGFloat = 150
    /// The calorie ring in the tour art and the nutrition rings page.
    static let tourRing: CGFloat = 112
    /// The kg · lbs and ft/in · cm toggles.
    static let unitToggle: CGFloat = 224
    /// Skip and Maybe later keep a wide tap area.
    static let linkMinWidth: CGFloat = 128
    /// Side and top inset that keeps hero art clear of the edges.
    static let heroInset: CGFloat = 64
    /// The crests on the first tour page: small, regular and the centre one.
    static let crestSmall: CGFloat = 54
    static let crest: CGFloat = 72
    static let crestLarge: CGFloat = 90
    /// The phone outline on the nutrition intro pages.
    static let phoneRadius: CGFloat = 44
    static let phoneBezel: CGFloat = 8
    /// A line chart's dots.
    static let chartDot: CGFloat = 10
    static let chartFlag: CGFloat = 28
    /// The row of axis labels under the potential chart.
    static let chartAxis: CGFloat = 16
    /// The experience option's level bars.
    static let levelBarWidth: CGFloat = 5
    static let levelBarGap: CGFloat = 3
}

extension Theme.Fit {
    /// The hero number of a ruler.
    static let hero: CGFloat = 0.6
}

extension Motion {
    /// A finished commit waits this long before moving on, so the success state is seen.
    static let commitSettle = Duration.milliseconds(900)
}

extension Theme.Size {
    /// The lifter row on the welcome page: side avatars and the centre one.
    static let welcomeAvatar: CGFloat = 56
    static let welcomeAvatarCenter: CGFloat = 84
}

extension Theme.Size {
    /// Kip on the reassurance pages, between the bubble size and the info-page size.
    static let mascotMedium: CGFloat = 180
}
