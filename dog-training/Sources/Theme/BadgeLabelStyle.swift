import SwiftUI

/// A list label with its symbol in a small soft disc, for the Settings rows. The disc scales with
/// the text so it never crowds the title at larger sizes.
struct BadgeLabelStyle: LabelStyle {
    @ScaledMetric(relativeTo: .body) private var disc: CGFloat = 32

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            configuration.icon
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: disc, height: disc)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            configuration.title
        }
    }
}

extension LabelStyle where Self == BadgeLabelStyle {
    static var badge: BadgeLabelStyle { BadgeLabelStyle() }
}
