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

    /// Returns what to tell the person, or nil when it worked or they cancelled.
    func purchase(_ planID: PlanID) async -> Notice? {
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await service.purchase(planID) {
            case .unlocked: model?.entitled = true
            case .cancelled: break
            case .pending:
                return Notice(title: "Not active yet", message: "The App Store has not confirmed your subscription. If someone has to approve it, it unlocks after that. You can also try Restore in a moment.", tone: .warning)
            }
            return nil
        } catch {
            return Notice(title: "Purchase failed", message: "The purchase did not go through. \(error.localizedDescription)", tone: .failure)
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
                : Notice(title: "Nothing to restore", message: "No active subscription was found for this Apple ID.", tone: .warning)
        } catch {
            return Notice(title: "Restore failed", message: "Check your connection and try again.", tone: .failure)
        }
    }

    func resetMock() {
        (service as? MockPurchaseService)?.reset()
    }
}
