import SwiftData
import SwiftUI

/// The built-in paywall: a month of dots that fills once, the plan personalised with the habits the
/// onboarding created and the check-in time, the benefits, two plan keys side by side and the trial
/// as three dots on a line. The primary button sits in the same dock, at the same height, as the
/// onboarding button.
struct CustomPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Query private var habits: [Habit]
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var headline: String {
        switch habits.count {
        case 0: PaywallConfig.headline
        case 1: "Your habit is ready"
        default: "Your \(habits.count) habits are ready"
        }
    }

    private var subheadline: String {
        let checkin = model.checkin
        guard !habits.isEmpty else { return PaywallConfig.subheadline }
        return "\(checkin.label) check-in at \(checkin.formatted). \(PaywallConfig.subheadline)"
    }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return PaywallConfig.cta
    }

    private var dockNote: String {
        guard let plan = selectedPlan, let days = plan.trialDays else { return PaywallConfig.footnote }
        return "Free for \(days) days, then \(plan.displayPrice) a \(plan.period). Cancel anytime."
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                MonthOfDots()

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                BenefitList()

                PlanKeys(
                    plans: store.plans,
                    selected: $selected,
                    savingsPercent: PlanMath.savingsPercent(store.plans),
                    isLoading: store.isLoadingPlans,
                    failed: store.plansFailed,
                    retry: retryPlans
                )

                if let plan = selectedPlan, let days = plan.trialDays {
                    TrialTimeline(days: days, price: plan.displayPrice, period: plan.period)
                        .transition(.opacity)
                }

                if selectedPlan?.trialDays != nil {
                    Text(PaywallConfig.footnote)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.md)
            .animation(Motion.step, value: selected)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionDock(
                note: dockNote,
                title: ctaTitle,
                isEnabled: selectedPlan != nil,
                isLoading: store.isWorking,
                action: purchase
            ) {
                Button("Restore", action: restore)
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                Button("Terms") { openURL(AppConfig.termsURL) }
                    .foregroundStyle(Theme.secondary)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                Button("Privacy") { openURL(AppConfig.privacyURL) }
                    .foregroundStyle(Theme.secondary)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            }
            .disabled(store.isWorking)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "The purchase did not go through", message: message)
            }
        }
    }

    private func retryPlans() {
        Task { await store.loadPlans() }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
