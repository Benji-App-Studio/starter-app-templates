import Observation
import SwiftUI

/// The paywall and Settings talk to this; it talks to the `PurchaseService` and keeps
/// `AppModel.entitled` current so the root view can route.
@Observable
final class PurchaseStore {
    private(set) var plans: [Plan] = []
    private(set) var isWorking = false
    /// True while plans are being fetched; the paywall shows placeholder rows instead of jumping.
    private(set) var isLoadingPlans = false
    /// True when the store could not be reached; the paywall offers a retry.
    private(set) var plansFailed = false

    private let service: any PurchaseService
    private weak var model: AppModel?

    var showsDashboardPaywall: Bool {
        service.supportsDashboardPaywall && PaywallConfig.style == .revenueCat
    }

    init(service: any PurchaseService) {
        self.service = service
    }

    func start(model: AppModel) async {
        self.model = model
        service.configure { [weak model] entitled in
            model?.entitled = entitled
        }
        if let entitled = try? await service.isEntitled() {
            model.entitled = entitled
        }
        await loadPlans()
    }

    func loadPlans() async {
        isLoadingPlans = true
        defer { isLoadingPlans = false }
        do {
            let plans = try await service.plans()
            self.plans = plans
            plansFailed = plans.isEmpty
        } catch {
            plansFailed = true
        }
    }

    /// Returns an error message to show, or nil when it worked or the person cancelled.
    func purchase(_ planID: PlanID) async -> String? {
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await service.purchase(planID) {
            case .unlocked:
                if let days = plans.first(where: { $0.id == planID })?.trialDays, days > 0 { model?.trialStartedAt = .now }
                model?.entitled = true
                return nil
            case .cancelled:
                return nil
            case .notUnlocked:
                return "Your payment is being checked and the app is not unlocked yet. If it does not open in a few minutes, tap Restore."
            }
        } catch {
            return "The purchase did not go through and nothing was charged. Check that you are online and signed in to the App Store, then try again. (\(error.localizedDescription))"
        }
    }

    /// Describes the outcome for an alert.
    func restore() async -> Notice {
        isWorking = true
        defer { isWorking = false }
        do {
            let active = try await service.restore()
            model?.entitled = active
            return active
                ? Notice(title: "Purchases restored", message: "Your subscription is active.")
                : Notice(title: "Nothing to restore", message: "No active subscription was found for this Apple ID.")
        } catch {
            return Notice(title: "Restore failed", message: "The App Store could not be reached. Check that you are online and signed in with the Apple ID you subscribed with, then try again.")
        }
    }

    func resetMock() {
        (service as? MockPurchaseService)?.reset()
    }
}
