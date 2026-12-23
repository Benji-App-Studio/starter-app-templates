import SwiftUI

/// "When your trial ends": a lock on a white tile and what read-only means, on an apricot wash.
struct TrialEndsCard: View {
    @ScaledMetric(relativeTo: .body) private var tile: CGFloat = 36

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: "lock.fill")
                .font(.body)
                .foregroundStyle(Theme.apricot)
                .frame(width: tile, height: tile)
                .background(Theme.surface, in: .rect(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(TrialConfig.endsTitle)
                    .font(Theme.Typeface.rowLabel)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(LocalizedStringKey(TrialConfig.endsMessage))
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink.opacity(0.8))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
