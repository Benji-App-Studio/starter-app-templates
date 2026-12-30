import Foundation

/// The trial length the onboarding and paywall talk about: the loaded plan's, or the configured one
/// until the store answers. Zero when the store's plan has no free trial, and then no page promises one.
enum TrialInfo {
    static func days(_ store: PurchaseStore) -> Int {
        if let plan = store.plans.first { return plan.trialDays ?? 0 }
        return PaywallConfig.plans.first(where: { $0.id == PaywallConfig.defaultPlan })?.trialDays ?? 0
    }
}
