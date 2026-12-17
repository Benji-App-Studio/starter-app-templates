import SwiftUI

/// Step one: Pip waves under a warm glow, three true facts stand between laurels, and the welcome
/// line carries the app's name in the accent.
struct WelcomeStep: View {
    let onStart: () -> Void
    @ScaledMetric(relativeTo: .title) private var laurelSize: CGFloat = 34
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        FillingScroll {
            content
        }
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: 0)
            Mascot(pose: .wave, size: Theme.Size.stepArt)
                .background {
                    Circle()
                        .fill(Theme.accent.opacity(0.18))
                        .blur(radius: 40)
                        .scaleEffect(1.1)
                }
                .modifier(BreathingEffect())
            VStack(spacing: Theme.Spacing.md) {
                ForEach(OnboardingConfig.welcomeFacts) { fact in
                    factRow(fact)
                }
            }
            Spacer(minLength: 0)
            AccentHeadline(lead: OnboardingConfig.welcomeLead, accent: OnboardingConfig.welcomeAccent,
                           tail: OnboardingConfig.welcomeTail)
            PrimaryButton(title: "Let's start", action: onStart)
                .accessibilityIdentifier("onboarding-start")
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.sm)
    }

    /// A laurel either side of a big value and its label, like an award. At accessibility sizes the
    /// laurels step aside so the words keep the full width.
    private func factRow(_ fact: WelcomeFact) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: "laurel.leading")
                    .font(.system(size: laurelSize, weight: .semibold))
            }
            VStack(spacing: 0) {
                Text(fact.value)
                    .font(Theme.Typeface.title2.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                Text(fact.label)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .frame(minWidth: 120)
            if !typeSize.isAccessibilitySize {
                Image(systemName: "laurel.trailing")
                    .font(.system(size: laurelSize, weight: .semibold))
            }
        }
        .foregroundStyle(Theme.gold)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(fact.value) \(fact.label)")
    }
}
