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
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if !typeSize.isAccessibilitySize {
                    PartnerArt(partner: model.partner, pose: "cheer")
                        .frame(height: 140)
                        .frame(maxWidth: .infinity)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline.replacingOccurrences(of: "{plan}", with: model.goal.plan.title))
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: Theme.Spacing.sm) {
                    plans
                    if let trialPlan, let days = trialPlan.trialDays {
                        TrialToggle(days: days, isOn: selected == trialPlan.id) { isOn in
                            selected = isOn ? trialPlan.id : (store.plans.first { $0.trialDays == nil }?.id ?? selected)
                        }
                    }
                    Button("See all plans") { showsAllPlans = true }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tapTarget)
                        .disabled(store.plans.isEmpty)
                }
                .animation(Motion.step, value: store.plans.isEmpty)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        Label {
                            Text(benefit.text).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }

                if typeSize.isAccessibilitySize {
                    finePrint
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .top) {
            HStack {
                Spacer()
                CloseButton(label: "Close and continue free", action: onClose)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.top, Theme.Spacing.xs)
            .background(Theme.background)
        }
        .safeAreaInset(edge: .bottom) { footer }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sheet(isPresented: $showsAllPlans) {
            AllPlansView(selected: $selected, savingsPercent: savingsPercent) { buy() }
        }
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
                PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil, isSelected: plan.id == selected) {
                    selected = plan.id
                }
            }
        }
    }

    /// At accessibility sizes only the button stays pinned (capped so it keeps to two lines);
    /// the renewal note and the links move to the end of the scroll.
    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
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
        return VStack(spacing: Theme.Spacing.xs) {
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
