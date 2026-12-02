import SwiftUI

/// "Choose a plan": the plan lines once prices are in, the same lines redacted while they load, and
/// a plain message with a retry when the App Store could not be reached.
struct PlanChoice: View {
    @Binding var selected: PlanID
    let savingsPercent: Int?

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        StatementSection(title: "Choose a plan") {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable(retry: retry)
                Rule()
            } else if store.plans.isEmpty {
                // The same lines, redacted, so nothing moves when the prices arrive.
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanStatementLine(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                    Rule()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(store.plans) { plan in
                    PlanStatementLine(
                        plan: plan,
                        savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                        isSelected: plan.id == selected
                    ) {
                        selected = plan.id
                    }
                    Rule()
                }
            }
        }
        .animation(Motion.step, value: store.plans.isEmpty)
        .animation(Motion.step, value: store.plansFailed)
    }

    private func retry() {
        Task { await store.loadPlans() }
    }
}
