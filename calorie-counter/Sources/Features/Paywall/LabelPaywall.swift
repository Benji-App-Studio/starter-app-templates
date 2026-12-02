import SwiftUI

/// The custom paywall, printed as "your plan": the finished ring, the personal headline, the benefits
/// as label lines with values, both plans as label lines (yearly preselected, with its weekly price
/// and savings), and the trial as three columns. The primary button sits where onboarding's did.
struct LabelPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        if let selectedPlan { return "Continue with \(selectedPlan.title.lowercased())" }
        return "Continue"
    }

    private var note: String {
        if let plan = selectedPlan, plan.trialDays != nil {
            return "Then \(plan.displayPrice) a \(plan.period). \(PaywallConfig.footnote)"
        }
        return PaywallConfig.footnote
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
        let target = model.dailyTarget
        let macros = model.macroTargets
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    CalorieRings(
                        size: Theme.Size.paywallRing,
                        totals: Totals(calories: target, protein: macros.protein, carbs: macros.carbs, fat: macros.fat),
                        target: target,
                        macroTargets: macros,
                        reading: .target
                    ) {
                        TargetReadout(target: target, ringSize: Theme.Size.paywallRing)
                    }
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(PaywallConfig.headline.replacing("{target}", with: target.formatted()))
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    LabelRule(weight: Theme.Rule.heavy)
                    VStack(spacing: 0) {
                        ForEach(PaywallConfig.benefits) { benefit in
                            BenefitLine(benefit: benefit, target: target)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Choose a plan")
                        .font(Theme.Typeface.section)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    LabelRule(weight: Theme.Rule.medium)
                    if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                        PlansUnavailable(retry: retryPlans)
                    } else if store.plans.isEmpty {
                        PlanSkeleton(selected: selected)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(store.plans) { plan in
                                PlanOptionLine(
                                    plan: plan,
                                    savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                    isSelected: plan.id == selected
                                ) {
                                    selected = plan.id
                                }
                            }
                        }
                        if let plan = selectedPlan, let days = plan.trialDays {
                            TrialColumns(days: days, price: plan.displayPrice)
                                .padding(.top, Theme.Spacing.xs)
                                .transition(.opacity)
                        }
                    }
                    LabelRule(weight: Theme.Rule.heavy)
                        .padding(.top, Theme.Spacing.xs)
                }
                .animation(Motion.step, value: selected)
                .animation(Motion.step, value: store.plans.isEmpty)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomBar(
                note: note,
                button: PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase)
            ) {
                TextLink(title: "Restore", action: restore)
                TextLink(title: "Terms") { openURL(AppConfig.termsURL) }
                TextLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
            }
            .disabled(store.isWorking)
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

    private func retryPlans() {
        Task { await store.loadPlans() }
    }
}
