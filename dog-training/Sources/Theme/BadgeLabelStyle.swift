import SwiftUI

/// A list label with its symbol in a small soft disc, for the Settings rows. Destructive rows pass
/// `Theme.danger` so the disc keeps the row's meaning.
struct BadgeLabelStyle: LabelStyle {
    var tint: Color = Theme.accent

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            BadgeIcon(tint: tint) { configuration.icon }
            configuration.title
        }
    }
}

extension LabelStyle where Self == BadgeLabelStyle {
    static var badge: BadgeLabelStyle { BadgeLabelStyle() }
    static func badge(tint: Color) -> BadgeLabelStyle { BadgeLabelStyle(tint: tint) }
}
