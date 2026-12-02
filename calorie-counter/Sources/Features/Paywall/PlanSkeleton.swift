import SwiftUI

/// The plan lines while prices load: the same rows (and the trial columns when the selected plan is
/// set up with a trial), redacted, so nothing moves when the real prices arrive.
struct PlanSkeleton: View {
    let selected: PlanID

    private var trialDays: Int? {
        PaywallConfig.plans.first { $0.id == selected }?.trialDays
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            VStack(spacing: 0) {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanOptionLine(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                }
            }
            if let trialDays {
                TrialColumns(days: trialDays, price: "$00.00")
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .redacted(reason: .placeholder)
        .disabled(true)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading plans")
    }
}
