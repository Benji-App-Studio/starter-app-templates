import SwiftUI

/// A line of onboarding copy with its symbol in a fixed round well, so every line's text starts at
/// the same edge whatever the symbol's width.
struct BulletRow: View {
    let symbol: String
    let text: String

    @ScaledMetric(relativeTo: .callout) private var well = Theme.Size.iconWell

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: well, height: well)
                .background(Theme.accentSoft, in: .circle)
                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + Theme.Spacing.xs }
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}
