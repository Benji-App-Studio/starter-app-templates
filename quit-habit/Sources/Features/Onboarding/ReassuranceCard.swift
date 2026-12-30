import SwiftUI

/// One fear answered: its art on top, how Clearstreak helps, and a short encouragement in accent.
struct ReassuranceCard: View {
    let fear: Fear

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            fear.art.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.reassuranceArt, height: Theme.Size.reassuranceArt)
                .accessibilityHidden(true)
            Text(fear.reassurance)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(fear.kicker)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.mintInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(fear.title). \(fear.reassurance) \(fear.kicker)")
    }
}
