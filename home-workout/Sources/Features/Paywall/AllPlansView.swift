import SwiftUI

/// Step 10: every plan side by side with what it costs over a year, opened from "See all plans".
struct AllPlansView: View {
    @Binding var selected: PlanID
    let savingsPercent: Int?
    let onBuy: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Every plan includes all of Rally Pro. Only the billing changes.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    ForEach(store.plans) { plan in
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                    isSelected: plan.id == selected) { selected = plan.id }
                            Text(detail(plan))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                                .padding(.horizontal, Theme.Spacing.xs)
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("All plans")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Continue with \(store.plans.first { $0.id == selected }?.title ?? "this plan")",
                              isLoading: store.isWorking) {
                    dismiss()
                    onBuy()
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.background)
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }

    private func detail(_ plan: Plan) -> String {
        let yearly = plan.id == .yearly ? plan.price : plan.price * 52
        let total = yearly.formatted(.currency(code: plan.currencyCode))
        let trial = plan.trialDays.map { "Starts with \($0) free days. " } ?? ""
        return "\(trial)About \(total) over a year."
    }
}
