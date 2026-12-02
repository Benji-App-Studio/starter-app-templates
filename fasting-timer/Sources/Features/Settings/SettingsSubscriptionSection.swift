import SwiftUI

/// Status, Restore purchases and Manage subscription.
struct SettingsSubscriptionSection: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Binding var notice: Notice?
    @Binding var showsManage: Bool

    var body: some View {
        SettingsSection(title: "Subscription") {
            SettingsRowContent(title: "Status", symbol: "checkmark.seal", value: model.entitled ? "Active" : "Not subscribed")
                .accessibilityElement(children: .combine)
            SettingsButton(title: store.isWorking ? "Restoring…" : "Restore purchases", symbol: "arrow.clockwise", action: restore)
                .disabled(store.isWorking)
            SettingsButton(title: "Manage subscription", symbol: "creditcard", accessory: "arrow.up.right", action: manage)
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func manage() {
        showsManage = true
    }
}
