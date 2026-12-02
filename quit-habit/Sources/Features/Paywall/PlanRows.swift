import SwiftUI

/// The two plans. While prices load the same rows show redacted, so nothing moves when they arrive;
/// if the store cannot be reached, a short message with Try again takes their place.
struct PlanRows: View {
    let plans: [Plan]
    let isLoading: Bool
    let failed: Bool
    @Binding var selected: PlanID
    let onRetry: () -> Void

    private var savingsPercent: Int? {
        guard let weekly = plans.first(where: { $0.id == .weekly }),
              let yearly = plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    private var showsFailure: Bool { plans.isEmpty && failed && !isLoading }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if showsFailure {
                PlansUnavailable(retry: onRetry)
            } else if plans.isEmpty {
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanRow(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                            .redacted(reason: .placeholder)
                            .disabled(true)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(plans) { plan in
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
        .animation(Motion.step, value: plans.isEmpty)
        .animation(Motion.step, value: showsFailure)
    }
}
