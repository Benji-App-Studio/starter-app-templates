import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard. Purchase and restore results flow back
/// through RevenueCat's customer info stream, which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    let onClose: () -> Void

    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: false)
            .overlay(alignment: .topTrailing) {
                CloseButton(action: onClose).padding(Theme.Spacing.sm)
            }
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
            .overlay(alignment: .topTrailing) {
                CloseButton(action: onClose).padding(Theme.Spacing.sm)
            }
        #endif
    }
}
