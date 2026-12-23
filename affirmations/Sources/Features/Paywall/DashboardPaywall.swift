import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard. Purchase and restore results flow back
/// through RevenueCat's customer info stream, which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: false)
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
        #endif
    }
}
