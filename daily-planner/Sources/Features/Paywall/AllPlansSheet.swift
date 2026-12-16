import SwiftUI

/// "Choose a plan": monthly, yearly with the trial, and lifetime.
struct AllPlansSheet: View {
    let onBuy: (PlanID) -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var selection: PlanID = PaywallConfig.defaultPlan

    var body: some View {
        ScrollView {
            plans
        }
        .safeAreaInset(edge: .bottom) { buyBar }
        .background(Theme.background)
        .presentationDetents([.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var plans: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Text("Choose a plan")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                SheetCloseButton { dismiss() }
            }
                .padding(.top, Theme.Spacing.lg)
            Laurel(text: "Private by design · works offline")
            VStack(spacing: Theme.Spacing.sm) {
                if store.isLoadingPlans && store.plans.isEmpty {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanRow(plan: .placeholder(for: config), isSelected: false) {}
                            .redacted(reason: .placeholder)
                    }
                } else {
                    ForEach(store.plans) { plan in
                        PlanRow(plan: plan, isSelected: selection == plan.id) { selection = plan.id }
                    }
                }
            }
            if store.plansFailed {
                Button("Couldn't load plans. Try again") { Task { await store.loadPlans() } }
                    .font(Theme.Typeface.caption.weight(.semibold))
            }
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
    }

    private var buyBar: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: selection == .yearly ? "Start free trial" : "Continue", isWorking: store.isWorking) {
                dismiss()
                onBuy(selection)
            }
            .disabled(store.plans.isEmpty || store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.background)
    }
}
