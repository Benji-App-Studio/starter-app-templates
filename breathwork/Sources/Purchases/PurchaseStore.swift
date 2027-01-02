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

    /// Buys a plan. Returns what to tell the person, or nil when it worked or they cancelled.
    func purchase(_ planID: PlanID) async -> Notice? {
        guard !isWorking else { return nil }
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await service.purchase(planID) {
            case .bought:
                model?.entitled = true
                return nil
            case .cancelled:
                return nil
            case .waiting:
                return Notice(title: "Waiting for approval",
                              message: "The App Store has your request. \(AppConfig.name) opens by itself as soon as it is approved.")
            case .paid:
                return Notice(title: "Thank you", message: "Your payment went through, but the App Store has not confirmed it yet. Tap Restore in a minute.")
            }
        } catch {
            return Notice(title: "That did not work", message: "\(error.localizedDescription) If the App Store took a payment, tap Restore.")
        }
    }

    /// Describes the outcome for an alert. Nil while another purchase or restore is at work.
    func restore() async -> Notice? {
        guard !isWorking else { return nil }
        isWorking = true
        defer { isWorking = false }
        do {
            let active = try await service.restore()
            model?.entitled = active
            return active
                ? Notice(title: "Purchases restored", message: "Your subscription is active.")
                : Notice(title: "Nothing to restore", message: "This Apple Account has no active subscription for \(AppConfig.name).")
        } catch {
            return Notice(title: "That did not work", message: "Check your connection and try again.")
        }
    }

    func resetMock() {
        (service as? MockPurchaseService)?.reset()
    }
}
