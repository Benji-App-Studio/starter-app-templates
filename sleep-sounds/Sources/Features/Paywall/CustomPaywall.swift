import SwiftUI

/// Two pages on the night sky. Page one: pick a plan. Page two: what is included, the trial
/// timeline and the price in words, then the purchase. The X is on both.
struct CustomPaywall: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var showsBenefits = false
    @State private var notice: Notice?
    @State private var isRestoring = false

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    var body: some View {
        ZStack {
            NightBackdrop()
            if showsBenefits {
                // Page two: the moon over the hills, full-bleed, darkening toward the text. Drawn as a
                // background so the filled image never widens the page.
                Color.clear
                    .background {
                        Image(decorative: "sky-hills")
                            .resizable()
                            .scaledToFill()
                    }
                    .overlay {
                        LinearGradient(
                            stops: [.init(color: .clear, location: 0.25), .init(color: Theme.skyTop.opacity(0.85), location: 0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .clipped()
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            Group {
                if showsBenefits {
                    benefitsPage
                } else {
                    plansPage
                }
            }
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .animation(Motion.step, value: showsBenefits)
        .task {
            if store.plans.isEmpty { await store.loadPlans() }
        }
        .noticeAlert($notice)
    }

    // MARK: Page one

    private var plansPage: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.moon)
                    .frame(width: 88, height: 88)
                    .background(Theme.skyCard, in: .circle)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(trialHeadline)
                        .font(Theme.Typeface.hero)
                        .foregroundStyle(Theme.onSky)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.planSubheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.onSkySecondary)
                }
                .multilineTextAlignment(.center)
                plans
                Label(selectedPlan?.trialDays == nil ? PaywallConfig.reassurance : PaywallConfig.trialReassurance, systemImage: "checkmark")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onSkySecondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar(showsBack: false) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footer(title: PaywallConfig.cta, footnote: nil, isPurchasing: false) { showsBenefits = true }
        }
    }

    @ViewBuilder private var plans: some View {
        if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
            PlansUnavailable { Task { await store.loadPlans() } }
        } else if store.plans.isEmpty {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanRow(plan: .placeholder(for: config), badge: config.badge, isSelected: false) {}
                }
            }
            .redacted(reason: .placeholder)
            .disabled(true)
        } else {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(store.plans) { plan in
                    PlanRow(plan: plan, badge: badge(for: plan.id), isSelected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: selected)
        }
    }

    // MARK: Page two

    private var benefitsPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                // Room for the moon above the headline.
                Color.clear.frame(height: 200)
                Text(trialHeadline)
                    .font(Theme.Typeface.hero)
                    .foregroundStyle(Theme.onSky)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { BenefitRow(benefit: $0) }
                }
                if let days = selectedPlan?.trialDays {
                    TrialTimeline(days: days)
                }
                // At the largest sizes the terms live here, so the pinned footer stays short.
                if dynamicTypeSize.isAccessibilitySize {
                    Text(priceLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onSkySecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar(showsBack: true) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            footer(
                title: purchaseTitle,
                footnote: dynamicTypeSize.isAccessibilitySize ? nil : priceLine,
                isPurchasing: store.isWorking && !isRestoring,
                action: purchase
            )
        }
    }

    // MARK: Pieces

    private func topBar(showsBack: Bool) -> some View {
        HStack {
            SkyCloseButton(action: onClose)
            Spacer()
            if showsBack {
                Button("Plans") { showsBenefits = false }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.onSkySecondary)
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .buttonStyle(PressStyle())
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .skyHeaderBar()
    }

    private func footer(title: String, footnote: String?, isPurchasing: Bool, action: @escaping () -> Void) -> some View {
        PaywallFooter(
            ctaTitle: title,
            footnote: footnote,
            isPurchasing: isPurchasing,
            isRestoring: isRestoring,
            canPurchase: selectedPlan != nil,
            onPurchase: action,
            onRestore: restore,
            onTerms: { openURL(AppConfig.termsURL) },
            onPrivacy: { openURL(AppConfig.privacyURL) }
        )
    }

    private func badge(for id: PlanID) -> String? {
        PaywallConfig.plans.first { $0.id == id }?.badge
    }

    private var trialHeadline: String {
        selectedPlan?.trialDays.map(PaywallConfig.trialHeadline) ?? PaywallConfig.planHeadline
    }

    private var purchaseTitle: String {
        selectedPlan?.trialDays.map(PaywallConfig.trialCTA) ?? PaywallConfig.cta
    }

    /// "Try 7 days free, then $3.33/month. Billed yearly at $39.99." in words, under the button.
    private var priceLine: String {
        guard let plan = selectedPlan else { return PaywallConfig.footnote }
        let billed = "Billed every \(plan.period) at \(plan.displayPrice)."
        if let days = plan.trialDays {
            return "\(days) days free, then \(plan.displayPricePerMonth)/month. \(billed) \(PaywallConfig.footnote)"
        }
        return "\(billed) \(PaywallConfig.footnote)"
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        isRestoring = true
        Task {
            notice = await store.restore()
            isRestoring = false
        }
    }
}
