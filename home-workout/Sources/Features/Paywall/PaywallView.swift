import SwiftUI

/// The soft paywall, step 9 of onboarding and the screen behind every locked item. The X closes it
/// and the app opens on the free Classic Seven. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
struct PaywallView: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            CustomPaywall(onClose: onClose)
        }
    }
}

private struct CustomPaywall: View {
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsAllPlans = false

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }
    private var trialPlan: Plan? { store.plans.first { $0.trialDays != nil } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return "Continue"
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
        GeometryReader { proxy in
            // On a small phone the trial switch moves up under the plans, so a price is always on screen.
            let scrollsTrial = typeSize.isAccessibilitySize || proxy.size.height < 700
            ScrollView {
                VStack(spacing: 0) {
                    hero(topInset: proxy.safeAreaInsets.top)
                    VStack(spacing: Theme.Spacing.md) {
                        plans
                        Button("See all plans") { showsAllPlans = true }
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .frame(minHeight: Theme.Size.tapTarget)
                            .disabled(store.plans.isEmpty)
                        if scrollsTrial { trialToggle }
                        if typeSize.isAccessibilitySize { finePrint }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm + 2)
                    .padding(.bottom, Theme.Spacing.lg)
                    .animation(Motion.step, value: store.plans.isEmpty)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom) { footer(showsTrial: !scrollsTrial) }
        }
        .overlay(alignment: .topTrailing) {
            CloseButton(label: "Close and continue free", action: onClose)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.xs)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sheet(isPresented: $showsAllPlans) {
            AllPlansView(selected: $selected, savingsPercent: savingsPercent, compareAt: compareAt) { buy() }
        }
    }

    /// The accent field: the partner in a white disc, the headline and what Pro adds, in white.
    private func hero(topInset: CGFloat) -> some View {
        VStack(spacing: Theme.Spacing.md) {
            if !typeSize.isAccessibilitySize {
                PartnerMotion(partner: model.partner, pose: "cheer", isPlaying: true)
                    .padding(Theme.Spacing.xs)
                    .frame(width: 64, height: 64)
                    .background(Theme.surface, in: .circle)
            }
            VStack(spacing: Theme.Spacing.xs) {
                Text(PaywallConfig.headline.replacingOccurrences(of: "{plan}", with: model.goal.plan.title))
                    .font(.system(.title, weight: .bold))
                    .foregroundStyle(Theme.onAccent)
                    .accessibilityAddTraits(.isHeader)
                Text(PaywallConfig.subheadline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.onAccentSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(PaywallConfig.benefits) { benefit in
                    Label {
                        Text(benefit.text)
                            .foregroundStyle(Theme.onAccent)
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Theme.onAccent)
                    }
                    .font(Theme.Typeface.callout.weight(.medium))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, Theme.Spacing.xxs)
        }
        .padding(.horizontal, Theme.Spacing.gutter + Theme.Spacing.xxs)
        // Without the art at accessibility sizes, the headline would sit beside the close button.
        .padding(.top, topInset + (typeSize.isAccessibilitySize ? 56 : Theme.Spacing.xs))
        .padding(.bottom, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        // Reaches above the top so a pull-down shows more red, not a gap.
        .background(ArcShape(depth: 22).fill(Theme.accent).padding(.top, -600))
    }

    @ViewBuilder private var trialToggle: some View {
        if let trialPlan, let days = trialPlan.trialDays {
            TrialToggle(days: days, isOn: selected == trialPlan.id) { isOn in
                selected = isOn ? trialPlan.id : (store.plans.first { $0.trialDays == nil }?.id ?? selected)
            }
        }
    }

    /// The yearly plan's cost if it were paid week by week, struck through on the yearly card.
    private var compareAt: String? {
        guard let weekly = store.plans.first(where: { $0.id == .weekly }), weekly.price > 0 else { return nil }
        return (weekly.price * 52).formatted(.currency(code: weekly.currencyCode))
    }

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
                PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                        compareAt: plan.id == .yearly ? compareAt : nil, isSelected: plan.id == selected) {
                    selected = plan.id
                }
            }
        }
    }

    /// At accessibility sizes only the button stays pinned (capped so it keeps to two lines);
    /// the renewal note and the links move to the end of the scroll.
    private func footer(showsTrial: Bool) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            if showsTrial { trialToggle }
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil) { buy() }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if !typeSize.isAccessibilitySize {
                finePrint
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private var finePrint: some View {
        let links = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.lg))
        return VStack(spacing: 0) {
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            links {
                Button("Restore") { Task { notice = await store.restore() } }
                    .frame(minHeight: Theme.Size.tapTarget)
                Button("Terms") { openURL(AppConfig.termsURL) }
                    .frame(minHeight: Theme.Size.tapTarget)
                Button("Privacy") { openURL(AppConfig.privacyURL) }
                    .frame(minHeight: Theme.Size.tapTarget)
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .disabled(store.isWorking)
        }
        .frame(maxWidth: .infinity)
    }

    private func buy() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }
}
