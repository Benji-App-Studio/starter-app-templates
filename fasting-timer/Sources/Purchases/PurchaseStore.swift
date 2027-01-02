import Observation
import SwiftUI

/// The plans page and Me talk to this; it talks to the `PurchaseService` and keeps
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

    func plan(_ id: PlanID) -> Plan? {
        plans.first { $0.id == id }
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

    /// What to say after it, or nil when it worked or was cancelled.
    func purchase(_ planID: PlanID) async -> Notice? {
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await service.purchase(planID) {
            case .active: model?.entitled = true
            case .cancelled: break
            case .pending: return Notice(title: "Waiting for approval", message: "Pro opens by itself as soon as the purchase is approved. You were not charged yet.")
            }
            return nil
        } catch {
            return Notice(title: "Not finished", message: "The purchase did not finish. Check that you are online and signed in to the App Store, then try again. If you were charged, tap Restore.")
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
                ? Notice(title: "Pro is active", message: "Your subscription is back.")
                : Notice(title: "Nothing to restore", message: "There is no active subscription for this Apple Account.")
        } catch {
            return Notice(title: "Not restored", message: "Check your connection and try again.")
        }
    }

    func resetPractice() {
        (service as? MockPurchaseService)?.reset()
    }
}
