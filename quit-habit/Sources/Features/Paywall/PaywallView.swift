import SwiftUI

/// The soft paywall: Premium benefits, three plans (annual with a trial selected), the purchase
/// button, Restore, Terms and Privacy, Close and "Continue with the free version". Shows the paywall
/// from the RevenueCat dashboard instead when `PaywallConfig.style` says so.
struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    /// Premium was opened by a new purchase.
    let onPurchased: () -> Void
    /// Closed without one, or opened again with Restore.
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var opened: Opening?

    private enum Opening {
        case purchase, restore
    }

    var body: some View {
        Group {
            if store.showsDashboardPaywall {
                DashboardPaywall(onPurchased: onPurchased)
            } else {
                page
            }
        }
        .overlay(alignment: .topTrailing) {
            IconButton(title: "Close", systemImage: "xmark", action: onClose)
                .background(Theme.onSky, in: .circle)
                .padding(.trailing, Theme.Spacing.gutter)
                .gustStill()
        }
    }

    private var page: some View {
        ScrollView {
            GustStack(alignment: .center, spacing: Theme.Spacing.md, from: 0) {
                PaywallHeader()
                PaywallPlans(selected: $selected)
                PaywallLinks(onRestore: restore, onTerms: openTerms, onPrivacy: openPrivacy)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PaywallFooter(selected: selected, onPurchase: purchase, onFree: onClose)
                .gustStill()
        }
        .noticeAlert($notice)
        .alert(PaywallConfig.purchasedTitle, isPresented: $opened.isPresent, presenting: opened) { opening in
            Button("OK") { opening == .purchase ? onPurchased() : onClose() }
        } message: { opening in
            Text(opening == .purchase ? PaywallConfig.purchasedMessage : PaywallConfig.restoredMessage)
        }
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: opened) { _, new in new != nil }
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: PaywallConfig.notUnlockedTitle, message: message)
            } else if model.entitled {
                opened = .purchase
            }
        }
    }

    private func restore() {
        Task {
            let outcome = await store.restore()
            if model.entitled { opened = .restore } else { notice = outcome }
        }
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }
}
