import Foundation

/// The trial length the onboarding and paywall talk about: the loaded plan's, else the configured one.
enum TrialInfo {
    static func days(_ store: PurchaseStore) -> Int {
        store.plans.first?.trialDays
            ?? PaywallConfig.plans.first(where: { $0.id == PaywallConfig.defaultPlan })?.trialDays
            ?? 7
    }
}
