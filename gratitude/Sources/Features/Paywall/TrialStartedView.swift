import SwiftUI

/// The full-screen welcome after a trial starts from the onboarding paywall, with a burst of confetti.
struct TrialStartedView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        ZStack {
            Backdrop()
            Confetti()
                .ignoresSafeArea()
                .allowsHitTesting(false)
            VStack(spacing: Theme.Spacing.lg) {
                Spacer(minLength: Theme.Spacing.lg)
                ArtImage("art-celebrate")
                    .frame(maxHeight: 240)
                    .scaleEffect(isShown || reduceMotion ? 1 : 0.9)
                    .opacity(isShown ? 1 : 0)
                VStack(spacing: Theme.Spacing.xs) {
                    Text("Your \(trialDays)-day free trial has started")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Everything is open. We'll remind you two days before the trial ends.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Theme.Spacing.lg)
                PrimaryButton(title: "Alright, let's go!") {
                    model.showsTrialStarted = false
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .sensoryFeedback(.success, trigger: isShown)
        .onAppear {
            withAnimation(Motion.screen) { isShown = true }
        }
    }

    private var trialDays: Int {
        store.plans.compactMap(\.trialDays).first ?? PaywallConfig.plans.compactMap(\.trialDays).first ?? 7
    }
}
