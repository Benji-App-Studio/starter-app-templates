import SwiftUI

/// The two plans as keys side by side; the chosen one fills with the accent. While prices load the
/// same two keys stand in, redacted, so nothing moves when they arrive; if the store cannot be
/// reached, a key-shaped message offers a retry. At accessibility text sizes the keys stack.
struct PlanKeys: View {
    let plans: [Plan]
    @Binding var selected: PlanID
    let savingsPercent: Int?
    let isLoading: Bool
    let failed: Bool
    let retry: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))

        Group {
            if plans.isEmpty && failed && !isLoading {
                PlansUnavailable(retry: retry)
                    .transition(.opacity)
            } else if plans.isEmpty {
                layout {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanKey(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                            .redacted(reason: .placeholder)
                            .disabled(true)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
                .transition(.opacity)
            } else {
                layout {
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
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: plans.isEmpty)
        .animation(Motion.step, value: failed)
    }
}
