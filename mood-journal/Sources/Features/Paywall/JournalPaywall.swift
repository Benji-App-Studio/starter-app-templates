import SwiftUI

/// The built-in paywall, a page of the journal: a year in pixels filling with colour once, a serif
/// headline with the person's own check-in hour, the two plans, what is kept, and the trial as three
/// moments. The button sits exactly where the onboarding button was. No close button on purpose.
struct JournalPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = PaywallConfig.defaultPlan
    @State private var revealed = 0.0
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    var body: some View {
        let hour = DayKey.hour(JournalConfig.defaultReminderHour(forAnswer: model.answer("checkInTime")))
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                PaywallYear(revealed: revealed)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .accessibilityAddTraits(.isHeader)
                    Text("Your \(hour) check-in is set. \(PaywallConfig.subheadline)")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: Theme.Spacing.xs) {
                    if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                        PlansUnavailable { Task { await store.loadPlans() } }
                    } else if store.plans.isEmpty {
                        // Same rows, redacted, so nothing moves when the prices arrive.
                        ForEach(PaywallConfig.plans, id: \.id) { config in
                            PlanChoiceRow(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                                .redacted(reason: .placeholder)
                                .disabled(true)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Loading plans")
                    } else {
                        ForEach(store.plans) { plan in
                            PlanChoiceRow(
                                plan: plan,
                                savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                isSelected: plan.id == selected
                            ) {
                                selected = plan.id
                            }
                        }
                    }
                }
                .animation(Motion.step, value: store.plans.isEmpty)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { BenefitLine(benefit: $0) }
                }

                if let days = selectedPlan?.trialDays {
                    TrialTimeline(days: days, price: selectedPlan?.displayPrice)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
            .animation(Motion.step, value: selected)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.paper)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomActionBar(
                note: note,
                button: PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase)
            ) {
                TextLink(title: "Restore", action: restore)
                    .disabled(store.isWorking)
                TextLink(title: "Terms") { openURL(AppConfig.termsURL) }
                TextLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
            }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .onAppear(perform: fill)
    }

    private var ctaTitle: String {
        guard let plan = selectedPlan else { return "Continue" }
        if let days = plan.trialDays { return "Start my \(days)-day free trial" }
        return "Continue for \(plan.displayPrice) a \(plan.period)"
    }

    /// The trial line above the button, then the store's small print.
    private var note: String {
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

    /// The year fills once; with Reduce Motion it is simply there.
    private func fill() {
        guard revealed == 0 else { return }
        if reduceMotion {
            revealed = 1
        } else {
            withAnimation(Motion.fill) { revealed = 1 }
        }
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
