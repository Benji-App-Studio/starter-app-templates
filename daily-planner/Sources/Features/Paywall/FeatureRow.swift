import SwiftUI

/// One thing Pro adds.
struct FeatureRow: View {
    let feature: ProFeature
    /// The column of signs grows with the text.
    @ScaledMetric(relativeTo: .headline) private var signWidth = 28.0

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: feature.symbol)
                .font(.headline)
                .foregroundStyle(.tint)
                .frame(width: signWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(feature.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Text(feature.text).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
