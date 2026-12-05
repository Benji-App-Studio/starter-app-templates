import SwiftUI

/// After buying from the onboarding paywall: what is unlocked now, and an optional reminder the
/// day before the trial turns into a paid year.
struct ProWelcomeView: View {
    @Environment(AppModel.self) private var model
    @State private var reminder = false
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isTrial: Bool { model.purchasedPlan == .yearly }
    private var trialDays: Int { PaywallConfig.plans.first { $0.id == .yearly }?.trialDays ?? 3 }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image(decorative: "lumi-cheer")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 190)
                    .scaleEffect(shown || reduceMotion ? 1 : 0.9)
                    .opacity(shown ? 1 : 0)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    HighlightTitle(before: "Welcome to \(AppConfig.name) ", highlight: "Pro", font: Theme.Typeface.title)
                        .multilineTextAlignment(.center)
                    Text(isTrial ? "Your free trial ends in \(trialDays) days." : "Everything is unlocked. Thank you.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                }
                if isTrial {
                    Toggle(isOn: $reminder) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Trial reminder").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                            Text(reminder ? "Enabled · we'll remind you the day before" : "A notification the day before it ends")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .contentTransition(.opacity)
                        }
                    }
                    .card()
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Now unlocked")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                    ForEach(PaywallConfig.features.filter { !$0.free }) { feature in
                        Label(feature.title, systemImage: feature.symbol)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Continue") {
                model.showsProWelcome = false
                model.paywallDismissed = true
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .onAppear {
            reminder = model.trialReminder
            withAnimation(Motion.screen) { shown = true }
        }
        .onChange(of: reminder) { _, on in
            model.trialReminder = on
            Task {
                if on {
                    if await Reminders.requestPermission() == .granted {
                        await Reminders.scheduleTrialReminder(trialDays: trialDays)
                    } else {
                        reminder = false
                    }
                } else {
                    Reminders.cancelTrialReminder()
                }
            }
        }
        .sensoryFeedback(.selection, trigger: reminder)
    }
}
