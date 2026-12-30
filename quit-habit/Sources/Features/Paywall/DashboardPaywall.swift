import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard. What it sells comes back through RevenueCat's
/// customer info, which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    let onPurchased: () -> Void

    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: false)
            .onPurchaseCompleted { _ in onPurchased() }
            .onRestoreCompleted { info in
                if info.entitlements.active[AppConfig.entitlementID] != nil { onPurchased() }
            }
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
        #endif
    }
}
