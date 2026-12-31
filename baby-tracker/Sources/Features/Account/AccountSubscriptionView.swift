import SwiftUI

/// Status, the free trial, subscribing, restoring and managing the App Store subscription.
struct AccountSubscriptionView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(PurchaseStore.self) private var store
    @State private var showsManage = false
    @State private var showsPlans = false
    @State private var notice: Notice?

    var body: some View {
        AccountPage(title: "Subscription") {
            FormGroup {
                AccountRowLabel(title: "Status", value: model.planLine, chevron: false)
                    .accessibilityElement(children: .combine)
                if !model.entitled, model.trialStartedAt != nil {
                    Button { navigator.path.append(.trial) } label: { AccountRowLabel(title: "Free trial details") }
                }
                Button { showsManage = true } label: { AccountRowLabel(title: "Manage") }
                if !model.entitled {
                    Button { showsPlans = true } label: { AccountActionLabel(title: "Subscribe") }
                }
                Button {
                    Task { notice = await store.restore() }
                } label: {
                    AccountActionLabel(title: store.isWorking ? "Restoring…" : "Restore purchases")
                }
                .disabled(store.isWorking)
            }
            .buttonStyle(PressStyle())
            .padding(.top, Theme.Spacing.md)
            AccountFootnote(text: "Subscriptions are billed and managed by the App Store. Deleting your data never cancels one.")
        }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }
}
