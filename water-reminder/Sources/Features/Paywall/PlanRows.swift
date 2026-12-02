import SwiftUI

/// The two plans as plain rows split by a hairline, yearly first with its weekly price and saving.
/// While prices load the same rows show redacted, so nothing moves when they arrive; if the store
/// cannot be reached, a short message with Try again takes their place.
struct PlanRows: View {
    let plans: [Plan]
    let isLoading: Bool
    let failed: Bool
    @Binding var selected: PlanID
    let onRetry: () -> Void

    private var ordered: [Plan] {
        plans.sorted { first, _ in first.id == .yearly }
    }

    private var placeholders: [Plan] {
        PaywallConfig.plans.map(Plan.placeholder(for:)).sorted { first, _ in first.id == .yearly }
    }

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
        VStack(spacing: 0) {
            Divider().overlay(Theme.hairline)
            if showsFailure {
                PlansUnavailable(retry: onRetry)
                Divider().overlay(Theme.hairline)
            } else if plans.isEmpty {
                VStack(spacing: 0) {
                    ForEach(placeholders) { plan in
                        PlanRow(plan: plan, savingsPercent: nil, isSelected: plan.id == selected) {}
                            .redacted(reason: .placeholder)
                            .disabled(true)
                        Divider().overlay(Theme.hairline)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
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
        .animation(Motion.step, value: plans.isEmpty)
        .animation(Motion.step, value: showsFailure)
    }
}
