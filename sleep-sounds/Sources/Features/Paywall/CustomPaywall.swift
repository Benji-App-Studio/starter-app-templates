import SwiftUI

/// Tonight's mix as the hero: the mesh in its hues with the mix named over it, then what is
/// included, the two plans as glass capsules and the trial dates. The button is pinned at the foot
/// of the screen like the onboarding button, with the terms and links beneath it.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var plan: NightPlan { NightPlanner.plan(for: model.answers) }
    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return PaywallConfig.trialCTA(days: days) }
        return PaywallConfig.cta
    }

    private var footnote: String {
        guard let plan = selectedPlan, let days = plan.trialDays else { return PaywallConfig.footnote }
        return "Free for \(days) days, then \(plan.displayPrice) per \(plan.period). \(PaywallConfig.footnote)"
    }

    /// How much less the yearly plan costs per week than the weekly one.
    private var savingsPercent: Int? {
        guard let weekly = store.plans.first(where: { $0.id == .weekly }),
              let yearly = store.plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                TonightHero(plan: plan)
                    .padding(.top, Theme.Spacing.hero)
                    .padding(.bottom, Theme.Spacing.xl)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        BenefitRow(benefit: benefit)
                    }
                }

                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(store.plans) { candidate in
                        PlanCapsule(
                            plan: candidate,
                            badge: PaywallConfig.plans.first { $0.id == candidate.id }?.badge,
                            savingsPercent: candidate.id == .yearly ? savingsPercent : nil,
                            isSelected: candidate.id == selected
                        ) {
                            selected = candidate.id
                        }
                    }
                }

                if let days = selectedPlan?.trialDays {
                    TrialTimeline(days: days)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
            .animation(Motion.step, value: selected)
        }
        .scrollIndicators(.hidden)
        .background(alignment: .top) {
            NightMesh(hues: plan.sounds.map { SoundLibrary.sound($0.id).hue })
                .containerRelativeFrame(.vertical) { length, _ in length * Theme.Proportion.mesh }
                .ignoresSafeArea()
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PaywallFooter(
                ctaTitle: ctaTitle,
                footnote: footnote,
                isWorking: store.isWorking,
                canPurchase: selectedPlan != nil,
                onPurchase: purchase,
                onRestore: restore,
                onTerms: { openURL(AppConfig.termsURL) },
                onPrivacy: { openURL(AppConfig.privacyURL) }
            )
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
