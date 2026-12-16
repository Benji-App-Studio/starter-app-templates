import SwiftUI

/// One fear answered: its art on top, how Clearstreak helps, and a short encouragement in accent.
struct ReassuranceCard: View {
    let fear: Fear

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            fear.art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.tile, height: Theme.Size.tile)
                .accessibilityHidden(true)
            Text(fear.reassurance)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(fear.kicker)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.mint)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(fear.title). \(fear.reassurance) \(fear.kicker)")
    }
}
