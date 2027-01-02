import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall that was designed in the RevenueCat dashboard (`PaywallConfig.style = .revenueCat`).
struct DashboardPaywall: View {
    let onClose: () -> Void

    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: true)
            .onRequestedDismissal(onClose)
        #else
        EmptyView()
        #endif
    }
}
