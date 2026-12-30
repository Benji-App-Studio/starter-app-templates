import SwiftUI
#if canImport(RevenueCatUI)
import RevenueCatUI
#endif

/// The paywall designed in the RevenueCat dashboard. Purchase and restore results flow back
/// through RevenueCat's customer info stream, which updates `AppModel.entitled`.
struct DashboardPaywall: View {
    @Environment(AppModel.self) private var model
    let close: () -> Void

    var body: some View {
        #if canImport(RevenueCatUI)
        RevenueCatUI.PaywallView(displayCloseButton: false)
            .onPurchaseCompleted { info in
                let access = info.entitlements.active[AppConfig.entitlementID]
                if access?.periodType == .trial { model.trialStartedAt = .now }
            }
            .overlay(alignment: .topLeading) {
                QuietButton(title: "Skip", action: close)
                    .padding(.horizontal, Theme.Spacing.gutter)
            }
        #else
        ContentUnavailableView("Paywall unavailable", systemImage: "lock")
        #endif
    }
}
