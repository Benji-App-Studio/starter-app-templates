import SwiftUI

/// The plan rows between hairlines, placeholders while prices load, and a retry if the store can't be reached.
struct PaywallPlans: View {
    @Environment(PurchaseStore.self) private var store
    @Binding var selected: PlanID

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            if store.plans.isEmpty {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanRow(plan: .placeholder(for: config), config: config, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                    Divider()
                }
                if store.plansFailed, !store.isLoadingPlans {
                    FieldMessage(text: "Prices couldn't load. Check your connection.", isProblem: true)
                    Button("Try again", action: retry)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.accentInk)
                        .frame(minHeight: Theme.Size.tapTarget)
                }
            } else {
                ForEach(store.plans) { plan in
                    if let config = PaywallConfig.config(for: plan.id) {
                        PlanRow(plan: plan, config: config, isSelected: plan.id == selected) {
                            selected = plan.id
                        }
                        Divider()
                    }
                }
            }
        }
    }

    private func retry() {
        Task { await store.loadPlans() }
    }
}
