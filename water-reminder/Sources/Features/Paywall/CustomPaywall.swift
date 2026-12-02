import SwiftUI

/// The built-in paywall: the glass full and the plan it stands for, what the subscription includes,
/// and two plain plan rows. The button is pinned where onboarding's was.
struct CustomPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(PurchaseStore.self) private var store
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                PaywallHero(goalMl: settings.goalMl(answers: model.answers), unit: settings.unit, schedule: settings.schedule)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits(window: settings.schedule.windowText)) { benefit in
                        PlainLine(symbol: benefit.symbol, text: benefit.text)
                    }
                }

                PlanRows(
                    plans: store.plans,
                    isLoading: store.isLoadingPlans,
                    failed: store.plansFailed,
                    selected: $selected,
                    onRetry: retryPlans
                )
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PaywallFooter(plan: selectedPlan, onPurchase: purchase, onRestore: restore)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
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
