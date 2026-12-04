import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard, used when `PaywallConfig.style == .revenueCat`
/// and a key is set. Its own close button is off: `PaywallView` and `PaywallSheet` lay the soft
/// paywall's X on top. Purchase and restore results flow back through RevenueCat's customer info
/// stream, which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: false)
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
        #endif
    }
}
