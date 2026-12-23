import SwiftUI

/// "View all plans": every plan as a selectable row, with the default preselected.
struct PlansSheet: View {
    @Binding var selected: PlanID
    let purchase: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(rows) { plan in
                        PlanRow(plan: plan, isSelected: plan.id == selected) { selected = plan.id }
                    }
                    BenefitList()
                        .padding(.top, Theme.Spacing.sm)
                    Text(PaywallConfig.footnote)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .padding(.top, Theme.Spacing.xs)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Backdrop())
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Continue", isLoading: store.isWorking, action: purchase)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .navigationTitle("All plans")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
        .presentationDetents([.large])
    }

    private var rows: [Plan] {
        store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder(for:)) : store.plans
    }
}
