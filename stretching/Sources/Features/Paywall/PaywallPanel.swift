import SwiftUI

/// The words, the plans and the button of the paywall. The price of the chosen plan is always on the
/// screen, right under the button.
struct PaywallPanel: View {
    let topic: PaywallTopic
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var savingsPercent: Int? {
        guard let monthly = store.plans.first(where: { $0.id == .monthly }),
              let yearly = store.plans.first(where: { $0.id == .yearly }),
              monthly.pricePerWeek > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / monthly.pricePerWeek).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        WrittenText(text: topic.headline, delay: 0.2)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(PaywallConfig.subheadline)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .risesIn(3)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: Theme.Spacing.xs) { plans }
                        .risesIn(5)
                    if let plan = selectedPlan, let days = plan.trialDays {
                        TrialLine(milestones: PaywallConfig.timeline(days: days, price: plan.displayPrice, period: plan.period))
                            .risesIn(7)
                    }
                    benefits
                        .risesIn(9)
                    if typeSize.isAccessibilitySize { links }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.lg)
                .animation(Motion.step, value: selected)
                .animation(Motion.step, value: store.plans)
            }
            .scrollIndicators(.hidden)
            footer
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    // MARK: Plans

    @ViewBuilder private var plans: some View {
        if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
            PlansUnavailable { Task { await store.loadPlans() } }
        } else if store.plans.isEmpty {
            ForEach(PaywallConfig.plans, id: \.id) { config in
                PlanRow(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                    .redacted(reason: .placeholder)
                    .disabled(true)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Loading plans")
        } else {
            ForEach(store.plans) { plan in
                PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil, isSelected: plan.id == selected) {
                    selected = plan.id
                }
            }
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits) { benefit in
                IconLine(symbol: benefit.symbol, text: benefit.text)
            }
        }
        .card()
    }

    // MARK: The button

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: buttonTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: buy)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Text(priceLine)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
                .multilineTextAlignment(.center)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            if !typeSize.isAccessibilitySize { links }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private var buttonTitle: String {
        selectedPlan?.trialDays.map { "Start my \($0) free days" } ?? "Continue"
    }

    private var priceLine: String {
        guard let plan = selectedPlan else { return " " }
        let price = "\(plan.displayPrice) a \(plan.period)"
        return plan.trialDays.map { "\($0) days free, then \(price). Cancel anytime." } ?? "\(price). Cancel anytime."
    }

    private var links: some View {
        VStack(spacing: 0) {
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.lg) { linkButtons }
                VStack(spacing: 0) { linkButtons }
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .disabled(store.isWorking)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var linkButtons: some View {
        Button { Task { notice = await store.restore() } } label: { link("Restore") }
        Button { openURL(AppConfig.termsURL) } label: { link("Terms") }
        Button { openURL(AppConfig.privacyURL) } label: { link("Privacy") }
    }

    /// A short label with a full 44 pt tap area.
    private func link(_ title: String) -> some View {
        Text(title)
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
    }

    private func buy() {
        Task { notice = await store.purchase(selected) }
    }
}
