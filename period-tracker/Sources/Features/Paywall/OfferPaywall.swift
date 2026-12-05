import SwiftUI

struct OfferPaywall: View {
    let entry: PaywallEntry?
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?

    private var plan: Plan? { store.plans.first { $0.id == PaywallConfig.offerPlan } }
    private var trialDays: Int? { plan?.trialDays }

    private var headline: String {
        if let trialDays { return "\(trialDays)-day free trial".uppercased() }
        return "Petalday Pro".uppercased()
    }

    private var reason: String? {
        switch entry {
        case .routine: "Unlock every guided routine."
        case .report: "Share your cycle report with your doctor."
        case .plans, nil: nil
        }
    }

    private var priceLine: String {
        guard let plan else { return " " }
        if let trialDays {
            return "First \(trialDays == 7 ? "week" : "\(trialDays) days") free, then \(plan.displayPrice)/\(plan.period)"
        }
        return "\(plan.displayPrice)/\(plan.period)"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                ReviewCarousel()
                HStack(spacing: Theme.Spacing.xl) {
                    ForEach(PaywallConfig.proofPoints, id: \.label) { point in
                        ProofPoint(value: point.value, label: point.label)
                    }
                }
                Mascot(pose: .cheer, size: Theme.Size.heroArt)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text(reason ?? PaywallConfig.trialSubline)
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                    PlansUnavailable { Task { await store.loadPlans() } }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top) {
            HStack {
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.horizontal, Theme.Spacing.xs)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.sm) {
                Text(priceLine)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .redacted(reason: plan == nil ? .placeholder : [])
                PrimaryButton(
                    title: PaywallConfig.ctaTitle,
                    subtitle: trialDays == nil ? nil : "✓ \(PaywallConfig.ctaSubtitle)",
                    isLoading: store.isWorking,
                    isEnabled: plan != nil
                ) {
                    Task {
                        if let message = await store.purchase(PaywallConfig.offerPlan) {
                            notice = Notice(title: "Purchase failed", message: message)
                        }
                    }
                }
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                PaywallLinks(
                    onRestore: { Task { notice = await store.restore() } },
                    onTerms: { openURL(AppConfig.termsURL) },
                    onPrivacy: { openURL(AppConfig.privacyURL) }
                )
                .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
            // The pinned footer stops growing at the first accessibility size so the offer above it
            // keeps room to scroll at the largest sizes.
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background.ignoresSafeArea())
        .noticeAlert($notice)
    }
}
