import SwiftUI

/// The built-in paywall: the ring in its gold, goal-reached state with the plan from onboarding,
/// four benefits, and the plans as glass capsules pinned above the button. The button sits in the
/// same place as the onboarding button (shared `ActionFooter`).
struct CustomPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var plan: FastingProtocol {
        FastingProtocol.with(id: FastingPreferences.protocolID(forExperience: model.answer("experience")))
    }

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        guard let selectedPlan else { return "Continue" }
        if let days = selectedPlan.trialDays { return "Start my \(days)-day free trial" }
        return PaywallConfig.cta
            .replacing("{price}", with: selectedPlan.displayPrice)
            .replacing("{period}", with: selectedPlan.period)
    }

    private var caption: String {
        guard let selectedPlan, let days = selectedPlan.trialDays else { return PaywallConfig.footnote }
        return "Free for \(days) days, then \(selectedPlan.displayPrice) a \(selectedPlan.period). \(PaywallConfig.footnote)"
    }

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
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                FastingRing(tickCount: plan.fastHours, arcLength: 1, reached: true, stroke: Theme.Ring.compactStroke) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(plan.id)
                            .font(Theme.Typeface.stat)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                        Text("\(plan.fastHours) hours, done")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.gold)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                }
                .frame(width: Theme.Size.paywallRing, height: Theme.Size.paywallRing)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline.replacing("{plan}", with: plan.id))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        BenefitRow(benefit: benefit)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicatorsFlash(onAppear: true)
        .background(NightSky(dawn: 1))
        .safeAreaBar(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                GlassEffectContainer(spacing: Theme.Spacing.xs) {
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(store.plans) { plan in
                            PlanCapsule(
                                plan: plan,
                                savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                isSelected: plan.id == selected
                            ) {
                                selected = plan.id
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)

                ActionFooter(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase) {
                    Text(caption)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } links: {
                    PaywallLink(title: "Restore", action: restore)
                    PaywallLink(title: "Terms") { openURL(AppConfig.termsURL) }
                    PaywallLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
                }
                .disabled(store.isWorking)
            }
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
