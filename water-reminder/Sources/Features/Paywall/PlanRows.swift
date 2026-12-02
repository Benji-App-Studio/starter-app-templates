import SwiftUI

/// The two plans as plain rows split by a hairline, yearly first with its weekly price and saving.
struct PlanRows: View {
    let plans: [Plan]
    @Binding var selected: PlanID

    private var ordered: [Plan] {
        plans.sorted { first, _ in first.id == .yearly }
    }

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
                .frame(maxWidth: .infinity, minHeight: Theme.Size.row * 2)
        } else {
            VStack(spacing: 0) {
                Divider().overlay(Theme.hairline)
                ForEach(ordered) { plan in
                    PlanRow(
                        plan: plan,
                        savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                        isSelected: plan.id == selected
                    ) {
                        selected = plan.id
                    }
                    Divider().overlay(Theme.hairline)
                }
            }
        }
    }
}
