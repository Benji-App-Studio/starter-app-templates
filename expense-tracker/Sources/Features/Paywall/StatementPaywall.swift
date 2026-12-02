import SwiftUI

/// The paywall as a printed statement: the plan the person just built, what is included, the two
/// plans with dotted leaders to their prices, and the trial written as statement lines. The button
/// is pinned where the onboarding button was.
struct StatementPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        if let plan = selectedPlan { return "Continue with \(plan.title.lowercased())" }
        return "Continue"
    }

    private var footnote: String {
        guard let plan = selectedPlan, let days = plan.trialDays else { return PaywallConfig.footnote }
        return "Free for \(days) days, then \(plan.displayPrice) a \(plan.period). \(PaywallConfig.footnote)"
    }

    /// The trial the preselected plan is configured with, for the redacted lines while prices load.
    private var placeholderTrialDays: Int? {
        PaywallConfig.plans.first { $0.id == selected }?.trialDays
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
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    LedgerHeading()
                    StepTitle(title: PaywallConfig.headline, detail: PaywallConfig.subheadline, font: Theme.Typeface.display)
                }

                VStack(spacing: 0) {
                    LeaderRow(label: "Your daily number", labelStyle: Theme.ink) {
                        MoneyText(cents: LedgerEntry.dailyCents(answers: model.answers), currency: model.currency, color: Theme.accent)
                    }
                    .padding(.vertical, Theme.Spacing.sm)
                    Rule()
                    ForEach(PaywallConfig.benefits) { benefit in
                        BenefitLine(benefit: benefit)
                        Rule()
                    }
                }

                PlanChoice(selected: $selected, savingsPercent: savingsPercent)

                if let plan = selectedPlan, let days = plan.trialDays {
                    TrialStatement(trialDays: days, price: plan.displayPrice)
                        .transition(.opacity)
                } else if store.plans.isEmpty && (!store.plansFailed || store.isLoadingPlans), let days = placeholderTrialDays {
                    TrialStatement(trialDays: days, price: "$00.00")
                        .redacted(reason: .placeholder)
                        .accessibilityHidden(true)
                }

                // At accessibility sizes the footnote reads in the page, so the pinned area stays small.
                if dynamicTypeSize.isAccessibilitySize {
                    footnoteText
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
            .animation(Motion.step, value: selected)
            .animation(Motion.step, value: store.plans.isEmpty)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                if !dynamicTypeSize.isAccessibilitySize {
                    footnoteText
                        .multilineTextAlignment(.center)
                        .padding(.bottom, Theme.Spacing.sm)
                }
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase)
                // Same height as the empty row under the onboarding button, so the button does not move.
                PaywallLinks(onRestore: restore)
                    .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.paper)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var footnoteText: some View {
        Text(footnote)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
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
