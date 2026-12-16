import SwiftUI

/// The soft paywall: Premium benefits, three plans (annual with a trial selected), the purchase
/// button, Restore, Terms and Privacy, and "Continue with the free version".
struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    let onPurchased: () -> Void
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsPurchased = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                PaywallHeader()
                PaywallPlans(selected: $selected)
                PaywallLinks(onRestore: restore, onTerms: openTerms, onPrivacy: openPrivacy)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .statusBarScrim()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PaywallFooter(selected: selected, onPurchase: purchase, onFree: onClose)
        }
        .background(Theme.background)
        .noticeAlert($notice)
        .alert(PaywallConfig.purchasedTitle, isPresented: $showsPurchased) {
            Button("OK", action: onPurchased)
        } message: {
            Text(PaywallConfig.purchasedMessage)
        }
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: showsPurchased) { _, new in new }
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase didn't go through", message: message)
            } else if model.entitled {
                showsPurchased = true
            }
        }
    }

    private func restore() {
        Task {
            notice = await store.restore()
        }
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }
}
