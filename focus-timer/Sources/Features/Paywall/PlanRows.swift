import SwiftUI

/// The two plans as plain rows with a hairline between them. Yearly shows its weekly price and
/// what it saves against the weekly plan.
struct PlanRows: View {
    let plans: [Plan]
    @Binding var selected: PlanID

    private var savingsPercent: Int? {
        guard let weekly = plans.first(where: { $0.id == .weekly }),
              let yearly = plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        if plans.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
        } else {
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
}
