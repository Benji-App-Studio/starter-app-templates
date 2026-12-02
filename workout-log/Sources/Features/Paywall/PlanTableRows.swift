import SwiftUI

/// Both plans as two rows of one set table, yearly first.
struct PlanTableRows: View {
    let plans: [Plan]
    @Binding var selected: PlanID

    var body: some View {
        let ordered = plans.sorted { $0.id == .yearly && $1.id != .yearly }
        let savings = PlanMath.savingsPercent(plans)
        TablePanel {
            if ordered.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.row * 2)
            }
            ForEach(ordered.enumerated(), id: \.element.id) { offset, plan in
                if offset > 0 { TableDivider() }
                PlanRow(plan: plan, isSelected: plan.id == selected, savingsPercent: plan.id == .yearly ? savings : nil) {
                    selected = plan.id
                }
            }
        }
        .animation(Motion.quick, value: selected)
    }
}
