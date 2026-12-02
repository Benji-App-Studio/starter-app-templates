import SwiftUI

/// The built-in paywall: the dial you set up, with a full day's goal dots under it, then what the
/// subscription includes and two plain plan rows. The button is pinned where onboarding's was.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(FocusPreferences.self) private var preferences
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    /// While prices load, the trial line stands in from the configured plan (redacted), so it does
    /// not appear late and push the page; real plans then take over with the store's trial.
    private var isPlaceholder: Bool { store.plans.isEmpty && !store.plansFailed }

    private var trialDays: Int? {
        if let selectedPlan { return selectedPlan.trialDays }
        guard isPlaceholder else { return nil }
        return PaywallConfig.plans.first { $0.id == selected }?.trialDays
    }

    var body: some View {
        let settings = preferences.settings
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                PaywallHero(minutes: settings.focusMinutes, goal: settings.dailyGoal)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline(minutes: settings.focusMinutes))
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        PlanLine(symbol: benefit.symbol, text: benefit.text)
                    }
                }

                PlanRows(
                    plans: store.plans,
                    isLoading: store.isLoadingPlans,
                    failed: store.plansFailed,
                    onRetry: retryPlans,
                    selected: $selected
                )

                if let days = trialDays {
                    TrialTimeline(days: days)
                        .redacted(reason: isPlaceholder ? .placeholder : [])
                        .accessibilityHidden(isPlaceholder)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PaywallFooter(plan: selectedPlan, onPurchase: purchase, onRestore: restore)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .animation(Motion.quick, value: selected)
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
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
