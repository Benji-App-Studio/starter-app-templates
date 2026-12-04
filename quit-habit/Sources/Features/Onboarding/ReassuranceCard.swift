import SwiftUI

struct ReassuranceCard: View {
    let fear: Fear

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            fear.art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.tile, height: Theme.Size.tile)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(fear.title)
                    .font(Theme.Typeface.labelStrong)
                    .foregroundStyle(Theme.ink)
                Text(fear.reassurance)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(fear.kicker)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.mint)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
