import SwiftUI

/// The purchase button, the billing line and "Continue with the free version", pinned at the bottom.
struct PaywallFooter: View {
    @Environment(PurchaseStore.self) private var store
    let selected: PlanID
    let onPurchase: () -> Void
    let onFree: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: title, isLoading: store.isWorking, isEnabled: !store.plans.isEmpty, action: onPurchase)
            Text(selected == .lifetime ? "One payment. Yours forever." : PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            QuietButton(title: PaywallConfig.freeVersion, action: onFree)
                .disabled(store.isWorking)
        }
        // Pinned, so it stops growing at the largest standard size and leaves the plans room to scroll.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
        .background(alignment: .top) {
            // Plans scrolling under the footer fade out instead of being cut at a hard edge.
            LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .bottom)
                .frame(height: Theme.Spacing.section)
                .offset(y: -Theme.Spacing.section)
                .allowsHitTesting(false)
        }
    }

    private var title: String {
        if selected == .lifetime { return PaywallConfig.lifetimeCTA }
        let trial = store.plans.first { $0.id == selected }?.trialDays
        return trial == nil ? PaywallConfig.cta : PaywallConfig.trialCTA
    }
}
