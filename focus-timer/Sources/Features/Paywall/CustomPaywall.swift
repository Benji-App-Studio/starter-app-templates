import SwiftUI

/// The built-in paywall: the dial you set up, with a full day's goal dots under it, then what the
/// subscription includes and two plain plan rows. The button is pinned where onboarding's was.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(FocusPreferences.self) private var preferences
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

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

                PlanRows(plans: store.plans, selected: $selected)

                if let days = selectedPlan?.trialDays {
                    TrialTimeline(days: days)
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

    private func restore() {
        Task { notice = await store.restore() }
    }
}
