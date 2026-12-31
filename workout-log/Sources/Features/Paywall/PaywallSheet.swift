import SwiftUI

/// The plan page on its own, opened from a locked Pro feature through `Navigator.showsPaywall`.
/// The X dismisses it; so does a purchase or restore that unlocks Pro.
struct PaywallSheet: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var checkout = PlanCheckout()

    var body: some View {
        Group {
            if store.showsDashboardPaywall {
                DashboardPaywall()
                    .overlay(alignment: .topLeading) {
                        PaywallCloseButton { dismiss() }
                            .padding(Theme.Spacing.sm)
                    }
            } else {
                ScrollView {
                    PlanOffer(checkout: checkout)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xl)
                }
                .background { HeroBackdrop() }
                .safeAreaInset(edge: .top, spacing: 0) {
                    HStack {
                        PaywallCloseButton { dismiss() }
                        Spacer()
                    }
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.top, Theme.Spacing.xs)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    PlanDock(checkout: checkout) { dismiss() }
                }
                .noticeAlert($checkout.notice)
            }
        }
        .environment(\.colorScheme, .dark)
        .presentationBackground(Theme.heroBottom)
    }
}
