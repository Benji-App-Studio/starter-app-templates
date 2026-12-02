import Observation
import SwiftUI

/// The paywall and Settings talk to this; it talks to the `PurchaseService` and keeps
/// `AppModel.entitled` current so the root view can route.
@Observable
final class PurchaseStore {
    private(set) var plans: [Plan] = []
    private(set) var isWorking = false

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
        if let plans = try? await service.plans(), !plans.isEmpty {
            self.plans = plans
        }
    }

    /// Returns an error message to show, or nil when it worked or the person cancelled.
    func purchase(_ planID: PlanID) async -> String? {
        isWorking = true
        defer { isWorking = false }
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
        isWorking = true
        defer { isWorking = false }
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
