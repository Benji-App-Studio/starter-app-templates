import SwiftUI

/// "Did you know?": one fact on a glowing card, with Dozy reading about sound. Two dim cards peek
/// in at the edges, so the page reads as one card from a deck.
struct FactStep: View {
    let step: OnboardingStep

    var body: some View {
        ZStack {
            ghost.offset(x: -300)
            ghost.offset(x: 300)
            card.padding(.horizontal, Theme.Spacing.sm)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.xl)
    }

    private var card: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text(step.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.onSky)
                .accessibilityAddTraits(.isHeader)
            Text(LocalizedStringKey(step.body))
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onSky.opacity(0.9))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Image(decorative: "art-reading")
                .resizable()
                .scaledToFill()
                .frame(height: 250)
                .frame(maxWidth: .infinity)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .accessibilityHidden(true)
        }
        .padding(Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
        .background(Theme.skyTop.opacity(0.55), in: .rect(cornerRadius: Theme.Radius.sheet))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .strokeBorder(Theme.factEdge, lineWidth: 2)
        }
        .shadow(color: Theme.curveStart.opacity(0.45), radius: 24)
    }

    private var ghost: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.sheet)
            .fill(Theme.onSky.opacity(0.05))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                    .strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline)
            }
            .padding(.vertical, Theme.Spacing.xl)
            .accessibilityHidden(true)
    }
}
