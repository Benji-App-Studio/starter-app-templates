import SwiftUI

/// Status, Restore purchases and Manage subscription.
struct SettingsSubscriptionGroup: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Router.self) private var router
    @State private var showsManage = false
    @State private var notice: Notice?

    var body: some View {
        SettingsGroup(title: "Subscription") {
            SettingsRowLayout(symbol: "checkmark.seal", title: "Status") {
                Text(model.entitled ? "Active" : "Not subscribed")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(model.entitled ? Theme.accentInk : Theme.secondary)
            }
            .accessibilityElement(children: .combine)
            if !model.entitled {
                SettingsButtonRow(symbol: "sparkles", title: "Get \(AppConfig.name) Premium") { router.open(.paywall) }
            }
            SettingsButtonRow(
                symbol: "arrow.clockwise",
                title: store.isWorking ? "Restoring…" : "Restore purchases",
                accessory: nil,
                action: restore
            )
            .disabled(store.isWorking)
            .opacity(store.isWorking ? Theme.Fade.busy : 1)
            SettingsButtonRow(symbol: "creditcard", title: "Manage subscription", showsDivider: false, action: manage)
        }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func manage() {
        showsManage = true
    }
}
