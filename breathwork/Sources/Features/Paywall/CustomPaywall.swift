import SwiftUI

/// The hard paywall on the dusk gradient: orb art, three benefits, facts about what is inside,
/// two plans (yearly with a 7-day trial), and the main button pinned where onboarding's was.
/// Restore, Terms and Privacy sit under it, always reachable.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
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
                    ZStack {
                        RayBurst(color: Theme.Dusk.peach)
                        Image("art-orb")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 150)
                            .blendMode(.screen)
                    }
                    .frame(width: 180, height: 180)
                    .padding(.bottom, -Theme.Spacing.md)
                    .accessibilityHidden(true)
                    VStack(spacing: Theme.Spacing.sm) {
                        VStack(spacing: 0) {
                            Text(PaywallConfig.headline)
                                .font(Theme.Typeface.statement)
                            Text(PaywallConfig.headlineEmphasis)
                                .font(Theme.Typeface.emphasis)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                        Text(PaywallConfig.subheadline)
                            .font(Theme.Typeface.callout)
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
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(PaywallConfig.benefits) { benefit in
                HStack(spacing: Theme.Spacing.sm) {
                    IconImage(name: benefit.icon, size: 36)
                    Text(benefit.text)
                        .font(Theme.Typeface.callout.weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.Dusk.glass, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.Dusk.cardStroke, lineWidth: 1)
        }
    }

    private var facts: some View {
        HStack(spacing: 0) {
            ForEach(Array(PaywallConfig.facts.enumerated()), id: \.offset) { index, fact in
                if index > 0 {
                    Rectangle()
                        .fill(Theme.Dusk.cardStroke)
                        .frame(width: 1)
                        .padding(.vertical, Theme.Spacing.xxs)
                }
                VStack(spacing: 2) {
                    Text(fact.value).font(Theme.Typeface.title3.monospacedDigit())
                    Text(fact.label).font(Theme.Typeface.caption).foregroundStyle(Theme.Dusk.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, Theme.Spacing.xs)
    }

    @ViewBuilder private var plans: some View {
        let layout = VStackLayout(spacing: Theme.Spacing.lg)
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
