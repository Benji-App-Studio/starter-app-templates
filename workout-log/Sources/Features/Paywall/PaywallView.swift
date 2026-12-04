import SwiftUI

/// The soft onboarding paywall in three pages on the violet backdrop: the free-days offer, the trial
/// reminder choice, then the plans with an X that lets the user in without buying. Without a trial
/// on any plan the reminder page is skipped. With a RevenueCat key and `PaywallConfig.style ==
/// .revenueCat` the dashboard paywall is shown instead, with the same X.
struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = PaywallPage.offer
    @State private var reminderDays = PaywallConfig.reminderChoices[0]
    @State private var checkout = PlanCheckout()
    /// The first page rises in once; later pages use the step transition.
    @State private var hasRisen = false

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
    }

    private var pages: some View {
        ZStack {
            switch page {
            case .offer:
                OfferPage(trialDays: trialDays, name: model.profile.displayName, avatarAsset: model.profile.avatarAsset)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .reminder:
                ReminderPage(daysBefore: $reminderDays)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .plans:
                ScrollView {
                    PlanOffer(checkout: checkout)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xl)
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(hasRisen ? 1 : 0)
        .offset(y: hasRisen || reduceMotion ? 0 : Motion.rise)
        .background { HeroBackdrop() }
        .safeAreaInset(edge: .top, spacing: 0) {
            if page == .plans {
                HStack {
                    PaywallCloseButton(action: close)
                    Spacer()
                }
                .padding(.horizontal, Theme.Spacing.sm)
            }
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
        .onAppear { withAnimation(Motion.step) { hasRisen = true } }
    }

    private func go(to next: PaywallPage) {
        withAnimation(Motion.step) { page = next }
    }

    private func close() {
        model.paywallClosed = true
    }
}
