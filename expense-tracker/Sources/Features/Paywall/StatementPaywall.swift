import SwiftUI

/// The paywall as a printed statement: the plan the person just built, what is included, the two
/// plans with dotted leaders to their prices, and the trial written as statement lines. The button
/// is pinned where the onboarding button was.
struct StatementPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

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

                StatementSection(title: "Choose a plan") {
                    if store.plans.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.row)
                    } else {
                        ForEach(store.plans) { plan in
                            PlanStatementLine(
                                plan: plan,
                                savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                isSelected: plan.id == selected
                            ) {
                                selected = plan.id
                            }
                            Rule()
                        }
                    }
                }

                if let plan = selectedPlan, let days = plan.trialDays {
                    TrialStatement(trialDays: days, price: plan.displayPrice)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
            .animation(Motion.step, value: selected)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Text(footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.sm)
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase)
                // Same height as the empty row under the onboarding button, so the button does not move.
                HStack(spacing: Theme.Spacing.lg) {
                    Button("Restore", action: restore)
                    Button("Terms") { openURL(AppConfig.termsURL) }
                    Button("Privacy") { openURL(AppConfig.privacyURL) }
                }
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.hit)
                .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.paper)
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
