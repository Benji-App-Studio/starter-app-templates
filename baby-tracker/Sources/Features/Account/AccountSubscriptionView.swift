import SwiftUI

/// Status, the free trial, subscribing, restoring and managing the App Store subscription.
struct AccountSubscriptionView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var showsManage = false
    @State private var showsPlans = false
    @State private var notice: Notice?

    private var statusText: String {
        if model.entitled { return "Subscribed" }
        if model.isTrialActive { return "Free trial · \(model.trialDaysLeft) \(model.trialDaysLeft == 1 ? "day" : "days") left" }
        if model.trialStartedAt != nil { return "Trial ended · read-only" }
        return "No subscription"
    }

    var body: some View {
        AccountPage(title: "Subscription") {
            FormGroup {
                AccountRowLabel(title: "Status", value: statusText, chevron: false)
                    .accessibilityElement(children: .combine)
                if !model.entitled, model.trialStartedAt != nil {
                    NavigationLink { TrialDetailsView() } label: { AccountRowLabel(title: "Free trial details") }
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
            .buttonStyle(.plain)
            .padding(.top, Theme.Spacing.lg)
            AccountFootnote(text: "Subscriptions are billed and managed by the App Store. Deleting your data never cancels one.")
        }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .manageSubscriptionsSheet(isPresented: $showsManage)
        .noticeAlert($notice)
    }
}
