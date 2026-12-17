import SwiftUI

/// Paywall page one: Pip with a trophy and the invitation to try Pro for free.
struct PaywallIntroPage: View {
    let onContinue: () -> Void
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        FillingScroll {
            content
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onContinue)
                .accessibilityIdentifier("paywall-continue")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .bottomBarBackground()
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
            Mascot(pose: .trophy, size: typeSize.isAccessibilitySize ? Theme.Size.compactArt : Theme.Size.heroArt)
                .background {
                    Circle()
                        .fill(Theme.gold.opacity(0.2))
                        .blur(radius: 44)
                }
                .modifier(BreathingEffect())
            AccentHeadline(lead: PaywallConfig.introLead, accent: PaywallConfig.introAccent,
                           tail: PaywallConfig.introTail)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.lg)
    }
}
