import SwiftUI

/// One thing that is inside: a sign, what it is, and one plain sentence.
struct FeatureRow: View {
    let feature: PaywallFeature
    @ScaledMetric(relativeTo: .body) private var signWidth = 28.0

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: feature.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: signWidth)
            VStack(alignment: .leading, spacing: 1) {
                Text(feature.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(feature.text).font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
