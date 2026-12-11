import SwiftUI

/// The hard paywall on the dusk gradient: orb art, three benefits, facts about what is inside,
/// two plans (yearly with a 7-day trial), and the main button pinned where onboarding's was.
/// Restore, Terms and Privacy sit under it, always reachable.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        guard let plan = selectedPlan else { return "Continue" }
        if let days = plan.trialDays { return "Start my \(days)-day free trial" }
        return "Subscribe for \(plan.displayPrice) a month"
    }

    private var terms: String {
        guard let plan = selectedPlan else { return " " }
        if let days = plan.trialDays { return "\(days) days free, then \(plan.displayPrice) a \(plan.period)." }
        return "\(plan.displayPrice) a \(plan.period). Cancel anytime."
    }

    var body: some View {
        ZStack {
            DuskBackground()
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Image("art-orb")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 112, height: 112)
                        .mask(Circle().padding(6))
                        .accessibilityHidden(true)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(PaywallConfig.headline)
                            .font(Theme.Typeface.hero)
                            .accessibilityAddTraits(.isHeader)
                        Text(PaywallConfig.subheadline)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.Dusk.secondary)
                    }
                    .multilineTextAlignment(.center)
                    benefits
                    plans
                    Text(terms)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .contentTransition(.opacity)
                    facts
                    Text(PaywallConfig.footnote)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.Dusk.secondary)
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Theme.Dusk.ink)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) { dock }
        }
        .preferredColorScheme(.dark)
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .animation(Motion.quick, value: selected)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .foregroundStyle(Theme.Dusk.coral)
                        .frame(width: 26)
                        .accessibilityHidden(true)
                    Text(benefit.text)
                        .font(Theme.Typeface.callout)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Dusk.card, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var facts: some View {
        HStack(spacing: 0) {
            ForEach(PaywallConfig.facts, id: \.label) { fact in
                VStack(spacing: 2) {
                    Text(fact.value).font(Theme.Typeface.title.monospacedDigit())
                    Text(fact.label).font(Theme.Typeface.caption).foregroundStyle(Theme.Dusk.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder private var plans: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.lg))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        Group {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
                    .environment(\.colorScheme, .light)
            } else if store.plans.isEmpty {
                layout {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanCard(plan: .placeholder(for: config), isSelected: config.id == selected) {}
                            .redacted(reason: .placeholder)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                layout {
                    ForEach(store.plans) { plan in
                        PlanCard(plan: plan, isSelected: plan.id == selected) { selected = plan.id }
                    }
                }
            }
        }
        .padding(.top, Theme.Spacing.sm)
        .animation(Motion.step, value: store.plans.isEmpty)
    }

    private var dock: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: ctaTitle, look: .dusk, isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                Task {
                    if let message = await store.purchase(selected) {
                        notice = Notice(title: "Purchase failed", message: message)
                    }
                }
            }
            ViewThatFits {
                HStack(spacing: Theme.Spacing.md) { links }
                VStack(spacing: 0) { links }
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.Dusk.secondary)
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(Theme.Dusk.low.ignoresSafeArea(edges: .bottom))
    }

    @ViewBuilder private var links: some View {
        TextLink(title: "Restore") { Task { notice = await store.restore() } }
        TextLink(title: "Terms") { openURL(AppConfig.termsURL) }
        TextLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
    }
}
