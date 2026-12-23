import SwiftUI

/// Shown from the banner once subscribed.
struct SubscriptionView: View {
    @State private var showsManage = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(decorative: "pro-badge")
                .resizable()
                .scaledToFit()
                .frame(height: 140)
                .accessibilityHidden(true)
            Text("Thanks for using Dayline Pro")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("Repeating tasks, custom alerts and the full icon library are yours. Your plan renews through the App Store until you cancel.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            PrimaryButton(title: "Manage Subscription") { showsManage = true }
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
        .manageSubscriptionsSheet(isPresented: $showsManage)
    }
}
