import SwiftUI

/// Step 10: every plan as a card, the chosen one filled, opened from "See all plans".
struct AllPlansView: View {
    @Binding var selected: PlanID
    let savingsPercent: Int?
    let compareAt: String?
    let onBuy: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg + 2) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Choose how you pay for Pro")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("Every plan includes all of \(AppConfig.name) Pro. Only the billing changes.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.xs)
                    ForEach(store.plans) { plan in
                        PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                compareAt: plan.id == .yearly ? compareAt : nil,
                                isSelected: plan.id == selected, filled: true) { selected = plan.id }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: Theme.Spacing.xs) {
                    PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                        dismiss()
                        onBuy()
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    if let selectedPlan {
                        Text(terms(selectedPlan))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .contentTransition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
                .animation(Motion.quick, value: selected)
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return "Continue with \(selectedPlan?.title ?? "this plan")"
    }

    private func terms(_ plan: Plan) -> String {
        if let days = plan.trialDays {
            return "Free for \(days) days, then \(plan.displayPrice) a \(plan.period). Cancel any time."
        }
        return "\(plan.displayPrice) a \(plan.period). Cancel any time."
    }
}
