import SwiftUI

/// The plans above the paywall button. While prices load, the same capsules show redacted so
/// nothing moves when they arrive; if the App Store cannot be reached, a glass note with a retry
/// takes their place at the same height.
struct PlanOptions: View {
    @Environment(PurchaseStore.self) private var store
    let savingsPercent: Int?
    @Binding var selected: PlanID

    var body: some View {
        GlassEffectContainer(spacing: Theme.Spacing.xs) {
            VStack(spacing: Theme.Spacing.xs) {
                if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                    PlansUnavailable(onRetry: retry)
                        .transition(.opacity)
                } else if store.plans.isEmpty {
                    PlanSkeleton(selected: selected)
                        .transition(.opacity)
                } else {
                    ForEach(store.plans) { plan in
                        PlanCapsule(
                            plan: plan,
                            savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                            isSelected: plan.id == selected
                        ) {
                            selected = plan.id
                        }
                    }
                    .transition(.opacity)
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
