import SwiftUI

/// "End practising?" over the dimmed player. Staying is the main action.
struct EndPracticeDialog: View {
    let onStay: () -> Void
    let onEnd: () -> Void

    var body: some View {
        ZStack {
            Theme.scrim.opacity(0.55).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.md) {
                Image(systemName: "figure.cooldown")
                    .font(.system(size: 40))
                    .foregroundStyle(Theme.gold)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("End practising?")
                        .font(Theme.Typeface.title2)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Are you sure you want to end this routine? It will not be saved.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                PrimaryButton(title: "No, go back", action: onStay)
                LinkButton(title: "Yes, I'm sure", action: onEnd)
            }
            .padding(Theme.Spacing.xl)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .padding(.horizontal, Theme.Spacing.section)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .accessibilityAddTraits(.isModal)
    }
}
