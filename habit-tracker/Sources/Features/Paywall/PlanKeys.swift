import SwiftUI

/// The two plans as keys side by side; the chosen one fills with the accent.
struct PlanKeys: View {
    let plans: [Plan]
    @Binding var selected: PlanID
    let savingsPercent: Int?

    var body: some View {
        if plans.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: Theme.Size.planKey)
        } else {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                ForEach(plans) { plan in
                    PlanKey(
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
}
