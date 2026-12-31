import SwiftUI

/// The plan page's content: the headline, the trial timeline, both plans (yearly first, with its
/// saving) and any purchase error. The headline and timeline follow the offer, not the pick, so
/// nothing above the cards moves while choosing.
struct PlanOffer: View {
    @Bindable var checkout: PlanCheckout
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store

    private var trialDays: Int? { PlanCheckout.offerTrialDays(store.plans) }

    private var ordered: [Plan] {
        store.plans.sorted { $0.id == .yearly && $1.id != .yearly }
    }

    var body: some View {
        RackStack(alignment: .center, spacing: Theme.Spacing.xl, from: 0) {
            Text(PaywallConfig.planHeadline(trialDays: trialDays))
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
                .accessibilityAddTraits(.isHeader)
            if let trialDays {
                TrialTimeline(trialDays: trialDays, reminderDaysBefore: model.trialReminderDays)
                    .transition(.opacity)
            }
            plans
            if let error = checkout.error {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.danger)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: store.plans)
        .animation(Motion.step, value: store.plansFailed)
        .animation(Motion.step, value: checkout.error)
        .sensoryFeedback(.selection, trigger: checkout.selected)
        .onChange(of: store.plans, initial: true) { _, plans in checkout.keepSelectionValid(plans) }
    }

    @ViewBuilder
    private var plans: some View {
        VStack(spacing: Theme.Spacing.md) {
            if ordered.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if ordered.isEmpty {
                ForEach(PaywallConfig.plans.sorted { $0.id == .yearly && $1.id != .yearly }, id: \.id) { config in
                    PlanChoiceCard(plan: .placeholder(for: config), isSelected: config.id == checkout.selected, savingsPercent: nil) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                let savings = PlanMath.savingsPercent(store.plans)
                ForEach(ordered) { plan in
                    PlanChoiceCard(plan: plan, isSelected: plan.id == checkout.selected,
                             savingsPercent: plan.id == .yearly ? savings : nil) {
                        checkout.selected = plan.id
                        checkout.error = nil
                    }
                }
            }
        }
    }
}
