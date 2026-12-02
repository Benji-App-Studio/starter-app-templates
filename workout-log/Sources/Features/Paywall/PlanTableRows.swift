import SwiftUI

/// Both plans as two rows of one set table, yearly first. While prices load the same two rows show
/// redacted, so nothing moves when they arrive; if the App Store cannot be reached, a row says so and
/// offers Try again in their place.
struct PlanTableRows: View {
    let plans: [Plan]
    let isLoading: Bool
    let failed: Bool
    @Binding var selected: PlanID
    let retry: () -> Void

    var body: some View {
        let ordered = plans.sorted { $0.id == .yearly && $1.id != .yearly }
        let savings = PlanMath.savingsPercent(plans)
        TablePanel {
            if ordered.isEmpty && failed && !isLoading {
                PlansUnavailable(retry: retry)
            } else if ordered.isEmpty {
                ForEach(PaywallConfig.plans.sorted { $0.id == .yearly && $1.id != .yearly }.enumerated(), id: \.element.id) { offset, config in
                    if offset > 0 { TableDivider() }
                    PlanRow(plan: .placeholder(for: config), isSelected: config.id == selected, savingsPercent: nil) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(ordered.enumerated(), id: \.element.id) { offset, plan in
                    if offset > 0 { TableDivider() }
                    PlanRow(plan: plan, isSelected: plan.id == selected, savingsPercent: plan.id == .yearly ? savings : nil) {
                        selected = plan.id
                    }
                }
            }
        }
        .animation(Motion.quick, value: selected)
        .animation(Motion.step, value: plans.isEmpty)
        .animation(Motion.step, value: failed)
    }
}
