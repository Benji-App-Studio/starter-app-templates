import SwiftUI

/// The configured plans as redacted capsules of the real shape, shown while prices load.
struct PlanSkeleton: View {
    let selected: PlanID

    var body: some View {
        ForEach(PaywallConfig.plans, id: \.id) { config in
            PlanCapsule(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                .redacted(reason: .placeholder)
                .disabled(true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading plans")
    }
}
