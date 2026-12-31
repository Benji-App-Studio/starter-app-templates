import SwiftUI

/// A short line with a symbol in front of it. The words of all lines start at the same place.
struct IconLine: View {
    let symbol: String
    let text: String
    @ScaledMetric(relativeTo: .callout) private var iconWidth: CGFloat = 24

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.accent)
                .frame(width: iconWidth)
                .accessibilityHidden(true)
            Text(text)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(Theme.Typeface.callout)
        .accessibilityElement(children: .combine)
    }
}
