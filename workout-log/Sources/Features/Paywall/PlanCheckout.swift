import Observation

/// The plan page's state, shared by its content and its dock: which plan is picked, the last purchase
/// error (shown inline) and the restore result (shown as an alert).
@Observable
final class PlanCheckout {
    var selected: PlanID = PaywallConfig.defaultPlan
    var error: String?
    var notice: Notice?

    func selectedPlan(in plans: [Plan]) -> Plan? {
        plans.first { $0.id == selected }
    }

    /// The longest trial any plan offers: page one's "N days free" and the timeline's N.
    static func offerTrialDays(_ plans: [Plan]) -> Int? {
        plans.compactMap(\.trialDays).max()
    }

    /// Keeps the pick on a plan the store actually returned.
    func keepSelectionValid(_ plans: [Plan]) {
        guard !plans.isEmpty, selectedPlan(in: plans) == nil else { return }
        selected = plans.first { $0.id == PaywallConfig.defaultPlan }?.id ?? plans[0].id
    }
}
