import SwiftUI

/// Paywall page one: Pip with a trophy and the invitation to try Pro for free.
struct PaywallIntroPage: View {
    let onContinue: () -> Void
    let onClose: () -> Void

    var body: some View {
        FillingScroll {
            content
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                CloseButton(action: onClose)
                    .accessibilityIdentifier("paywall-close")
            }
            Spacer(minLength: 0)
            Mascot(pose: .trophy, size: Theme.Size.heroArt)
                .modifier(BreathingEffect())
            VStack(spacing: Theme.Spacing.sm) {
                Text(PaywallConfig.introTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(PaywallConfig.introHighlight)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.accent)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            PrimaryButton(title: "Continue", action: onContinue)
                .accessibilityIdentifier("paywall-continue")
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.sm)
    }
}
