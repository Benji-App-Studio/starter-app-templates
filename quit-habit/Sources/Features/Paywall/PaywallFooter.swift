import SwiftUI

/// The purchase button, the billing line and "Continue with the free version", on a sheet pinned at the bottom.
struct PaywallFooter: View {
    @Environment(PurchaseStore.self) private var store
    let selected: PlanID
    let onPurchase: () -> Void
    let onFree: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: title, isLoading: store.isWorking, isEnabled: !store.plans.isEmpty, action: onPurchase)
            Text(PaywallConfig.footnote(for: store.plans.first { $0.id == selected }))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            QuietButton(title: PaywallConfig.freeVersion, action: onFree)
                .disabled(store.isWorking)
        }
        // Pinned, so it stops growing at the largest standard size and leaves the plans room to scroll.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                .fill(Theme.surface.raised)
                .ignoresSafeArea()
        }
    }

    private var title: String {
        if selected == .lifetime { return PaywallConfig.lifetimeCTA }
        let trial = store.plans.first { $0.id == selected }?.trialDays
        return trial == nil ? PaywallConfig.cta : PaywallConfig.trialCTA
    }
}
