import SwiftUI

/// The two plans as plain rows with a hairline between them. Yearly shows its weekly price and
/// what it saves against the weekly plan. While prices load the same rows stand in, redacted, so
/// nothing moves when they arrive; if the store cannot be reached, a retry takes their place.
struct PlanRows: View {
    let plans: [Plan]
    let isLoading: Bool
    let failed: Bool
    let onRetry: () -> Void
    @Binding var selected: PlanID

    /// Holds the "Save" column open in the placeholder so the yearly row keeps its real width.
    private static let placeholderSaving = 50

    private var savingsPercent: Int? {
        guard let weekly = plans.first(where: { $0.id == .weekly }),
              let yearly = plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        Group {
            if plans.isEmpty && failed && !isLoading {
                PlansUnavailable(onRetry: onRetry)
                    .transition(.opacity)
            } else if plans.isEmpty {
                PlanList(
                    plans: PaywallConfig.plans.map(Plan.placeholder(for:)),
                    savingsPercent: Self.placeholderSaving,
                    selected: $selected
                )
                .redacted(reason: .placeholder)
                .disabled(true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
                .transition(.opacity)
            } else {
                PlanList(plans: plans, savingsPercent: savingsPercent, selected: $selected)
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: plans.isEmpty)
        .animation(Motion.step, value: failed)
        .animation(Motion.step, value: isLoading)
    }
}
