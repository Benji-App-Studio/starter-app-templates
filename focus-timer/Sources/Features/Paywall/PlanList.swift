import SwiftUI

/// The plan rows themselves, a hairline between each. The saving shows on the yearly row.
struct PlanList: View {
    let plans: [Plan]
    let savingsPercent: Int?
    @Binding var selected: PlanID

    var body: some View {
        VStack(spacing: 0) {
            ForEach(plans) { plan in
                if plan.id != plans.first?.id {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: Theme.Stroke.hairline)
                }
                PlanRow(
                    plan: plan,
                    savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                    isSelected: plan.id == selected
                ) {
                    selected = plan.id
                }
            }
        }
    }
}
