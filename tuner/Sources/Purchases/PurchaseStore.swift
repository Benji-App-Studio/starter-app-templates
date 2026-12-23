import Observation
import SwiftUI

/// The paywall and Settings talk to this; it talks to the `PurchaseService` and keeps
/// `AppModel.entitled` current so the root view can route.
@Observable
final class PurchaseStore {
    private(set) var plans: [Plan] = []
    private(set) var isPurchasing = false
    private(set) var isRestoring = false
    /// Either a purchase or a restore is running; both buttons wait.
    var isWorking: Bool { isPurchasing || isRestoring }
    /// True while plans are being fetched; the paywall shows placeholder rows instead of jumping.
    private(set) var isLoadingPlans = false
    /// True when the store could not be reached; the paywall offers a retry.
    private(set) var plansFailed = false

    private let service: any PurchaseService
    private weak var model: AppModel?

    /// The entitlement as the app last heard it; true right after a purchase that went through.
    var isEntitledNow: Bool { model?.entitled ?? false }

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

    /// Returns an error message to show, or nil when it worked or the person cancelled.
    func purchase(_ planID: PlanID) async -> String? {
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            if try await service.purchase(planID) {
                model?.entitled = true
            }
            return nil
        } catch {
            return "The purchase did not go through. \(error.localizedDescription)"
        }
    }

    /// Describes the outcome for an alert.
    func restore() async -> Notice {
        isRestoring = true
        defer { isRestoring = false }
        do {
            let active = try await service.restore()
            model?.entitled = active
            return active
                ? Notice(title: "Purchases restored", message: "Your subscription is active.")
                : Notice(title: "Nothing to restore", message: "No active subscription was found for this Apple ID.")
        } catch {
            return Notice(title: "Restore failed", message: "Check your connection and try again.")
        }
    }

    func resetMock() {
        (service as? MockPurchaseService)?.reset()
    }
}
