import SwiftUI

/// The app's own price page: what was asked for, what Pro adds, the two plans, and above the button
/// exactly what will be paid and when.
struct CustomPaywall: View {
    let feature: ProFeature
    let isFirstRun: Bool
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var height: CGFloat = 800

    private var plans: [Plan] {
        store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder) : PaywallConfig.plans.compactMap { config in
            store.plans.first { $0.id == config.id }
        }
    }

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                PaywallHero(feature: feature, isFirstRun: isFirstRun, side: min(170, height * 0.19))
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(feature.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(feature.message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                .inked(1)
                if store.plansFailed {
                    PlansUnavailable { Task { await store.loadPlans() } }.inked(2)
                } else {
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(plans) { plan in
                            PlanCard(plan: plan, isSelected: plan.id == selected) { selected = plan.id }
                        }
                    }
                    .redacted(reason: store.plans.isEmpty ? .placeholder : [])
                    .inked(2)
                }
                benefits.inked(3)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close", action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, isFirstRun ? Theme.Spacing.xxs : Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xs)
            .background(Theme.background)
            .inked()
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .presentationBackground(Theme.background)
        .sensoryFeedback(.selection, trigger: selected)
        .noticeAlert($notice)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("With Pro")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(PaywallConfig.benefits.enumerated()), id: \.element) { index, benefit in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Circle()
                        .fill(HabitColor.allCases[index % HabitColor.allCases.count].ink)
                        .frame(width: 12, height: 12)
                        .accessibilityHidden(true)
                    Text(benefit)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var links: some View {
        HStack(spacing: 0) {
            link("Restore") { Task { notice = await store.restore() } }
            link("Terms") { openURL(AppConfig.termsURL) }
            link("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .disabled(store.isWorking)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if let plan = selectedPlan {
                Text(plan.terms)
                    .font(Theme.Typeface.captionStrong)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            PrimaryButton(
                title: selectedPlan?.trialDays == nil ? PaywallConfig.cta : PaywallConfig.trialCTA,
                isLoading: store.isWorking, isEnabled: selectedPlan != nil
            ) {
                Task { notice = await store.purchase(selected) }
            }
            links
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .frame(maxWidth: .infinity)
        .background(Theme.background)
        .inked(4)
    }
}
