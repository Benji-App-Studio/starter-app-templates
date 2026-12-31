import SwiftUI

/// The soft onboarding paywall in three pages on the violet backdrop: the free-days offer, the trial
/// reminder choice, then the plans. An X on each page lets the user in without buying. Without a trial
/// on any plan the reminder page is skipped. With a RevenueCat key and `PaywallConfig.style ==
/// .revenueCat` the dashboard paywall is shown instead, with the same X.
struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var page = PaywallPage.offer
    @State private var reminderDays = PaywallConfig.reminderChoices[0]
    @State private var checkout = PlanCheckout()

    private var trialDays: Int? { PlanCheckout.offerTrialDays(store.plans) }

    var body: some View {
        Group {
            if store.showsDashboardPaywall {
                DashboardPaywall()
                    .overlay(alignment: .topLeading) {
                        PaywallCloseButton(action: close)
                            .padding(.horizontal, Theme.Spacing.sm)
                    }
            } else {
                pages
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { reminderDays = model.trialReminderDays }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var pages: some View {
        TurningPages(step: page, isForward: true) { page in
            switch page {
            case .offer:
                OfferPage(trialDays: trialDays, name: model.profile.displayName, avatarAsset: model.profile.avatarAsset)
            case .reminder:
                ReminderPage(daysBefore: $reminderDays)
            case .plans:
                ScrollView {
                    PlanOffer(checkout: checkout)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xl)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { HeroBackdrop() }
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                PaywallCloseButton(action: close)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            switch page {
            case .offer:
                ActionDock(title: trialDays == nil ? PaywallConfig.offerButtonNoTrial : PaywallConfig.offerButton) {
                    go(to: trialDays == nil ? .plans : .reminder)
                }
            case .reminder:
                ActionDock(title: PaywallConfig.reminderButton) {
                    model.trialReminderDays = reminderDays
                    go(to: .plans)
                }
            case .plans:
                PlanDock(checkout: checkout) {}
            }
        }
        .noticeAlert($checkout.notice)
    }

    private func go(to next: PaywallPage) {
        page = next
    }

    private func close() {
        model.paywallClosed = true
    }
}
