import SwiftUI

/// Step 1: the mascot, the promise, "Get Started", and a restore path for people who already pay.
struct WelcomeStep: View {
    let next: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var notice: Notice?
    @State private var breathes = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: Theme.Spacing.lg)
            ArtImage("art-welcome")
                .frame(maxHeight: 280)
                .scaleEffect(breathes ? 1.03 : 1)
                .padding(.horizontal, Theme.Spacing.xl)
            VStack(spacing: Theme.Spacing.xs) {
                Text(OnboardingConfig.welcomeTitle)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(OnboardingConfig.welcomeSubtitle)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.lg)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Get Started", action: next)
                TextLinkButton(title: store.isWorking ? "Checking…" : OnboardingConfig.welcomeExisting) {
                    Task { await restore() }
                }
                .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .noticeAlert($notice)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: Motion.breath).repeatForever(autoreverses: true)) {
                breathes = true
            }
        }
    }

    private func restore() async {
        let result = await store.restore()
        if model.entitled {
            model.onboardingDone = true
        } else {
            notice = result
        }
    }
}
