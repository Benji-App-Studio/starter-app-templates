import SwiftUI

/// A settings row label: the symbol sits in a filled marigold disc, the title beside it.
struct SettingsIconLabelStyle: LabelStyle {
    var fill: Color = Theme.accent
    var glyph: Color = Theme.onAccent

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            configuration.icon
                // A fixed glyph size: it has to stay inside its disc at every text size.
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(glyph)
                .frame(width: Theme.Size.settingsIcon, height: Theme.Size.settingsIcon)
                .background(fill, in: .circle)
                .accessibilityHidden(true)
            configuration.title
        }
    }
}
