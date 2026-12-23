import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard, with its close button, since Rally's paywall
/// is soft. Purchase and restore results flow back through RevenueCat's customer info stream,
/// which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    let onClose: () -> Void

    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: true)
            .onRequestedDismissal(onClose)
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
        #endif
    }
}
