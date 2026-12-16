import SwiftUI

/// Hero, what you get, plan choice and a privacy promise, with the trial button pinned at the bottom.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        selectedPlan?.trialDays != nil ? "Start my free trial" : "Continue"
    }

    private var priceLine: String {
        guard let plan = selectedPlan else { return " " }
        if let days = plan.trialDays { return "\(days) days free, then \(plan.displayPrice)/\(plan.period)" }
        return "\(plan.displayPrice)/\(plan.period). Renews until you cancel."
    }

    private var savingsPercent: Int? {
        guard let monthly = store.plans.first(where: { $0.id == .monthly }),
              let yearly = store.plans.first(where: { $0.id == .yearly }),
              monthly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerMonth / monthly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                hero
                VStack(spacing: Theme.Spacing.xl) {
                    benefits
                    plans
                    promise
                    links
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .ignoresSafeArea(edges: .top)
        .safeAreaInset(edge: .bottom) { dock }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var hero: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(decorative: "TrailHero")
                .resizable()
                .scaledToFill()
                .frame(height: Theme.Size.paywallHero)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Theme.background.opacity(0), Theme.background], startPoint: .top, endPoint: .bottom)
                        .frame(height: Theme.Size.planCard)
                }
                .accessibilityHidden(true)
            Group {
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.paywallTitle)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                Text(priceLine)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: selected)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
    }

    /// Each benefit takes the color of the metric it belongs to, like the rest of the app.
    private let benefitTints = [Theme.Metric.steps, Theme.Metric.calories, Theme.Metric.distance,
                                Theme.Metric.floors, Theme.Metric.weight, Theme.Metric.minutes]

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(PaywallConfig.benefitsTitle.uppercased())
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.muted)
            ForEach(Array(PaywallConfig.benefits.enumerated()), id: \.element.id) { index, benefit in
                let tint = benefitTints[index % benefitTints.count]
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(tint)
                        .frame(width: Theme.Size.iconTile, height: Theme.Size.iconTile)
                        .background(tint.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.chip))
                        .accessibilityHidden(true)
                    Text(benefit.text)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .card()
    }

    private var plans: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(PaywallConfig.plansTitle.uppercased())
                .font(Theme.Typeface.micro)
                .foregroundStyle(Theme.muted)
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if store.plans.isEmpty {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanCard(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(store.plans) { plan in
                    PlanCard(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                             isSelected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
        }
        .animation(Motion.step, value: store.plans.isEmpty)
    }

    private var promise: some View {
        HStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .flag, size: Theme.Size.mascotPromise)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(PaywallConfig.promiseTitle)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(PaywallConfig.promiseBody)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .card()
    }

    private var links: some View {
        HStack(spacing: Theme.Spacing.lg) {
            TextLink(title: "Privacy Policy") { openURL(AppConfig.privacyURL) }
            TextLink(title: "Terms of Service") { openURL(AppConfig.termsURL) }
            TextLink(title: "Restore") { Task { notice = await store.restore() } }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(Theme.secondary)
        .frame(minHeight: Theme.Size.tap)
        .disabled(store.isWorking)
    }

    private var dock: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                Task {
                    if let message = await store.purchase(selected) {
                        notice = Notice(title: "Purchase failed", message: message)
                    }
                }
            }
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.background)
    }
}
