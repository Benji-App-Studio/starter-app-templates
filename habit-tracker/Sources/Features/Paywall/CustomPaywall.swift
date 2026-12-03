import SwiftUI

/// Hero on a pink wash with the close X, three proof lines, the plan cards side by side, the Pro
/// features, and restore and legal links; the trial button stays pinned at the bottom.
struct CustomPaywall: View {
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var error: String?

    private var plans: [Plan] {
        store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder) : PaywallConfig.plans.compactMap { config in
            store.plans.first { $0.id == config.id }
        }
    }

    private var selectedPlan: Plan? { plans.first { $0.id == selected } }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                hero
                proof
                if store.plansFailed {
                    PlansUnavailable { Task { await store.loadPlans() } }
                } else {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(plans) { plan in
                            PlanCard(plan: plan, weekly: plans.first { $0.id == .weekly }, isSelected: plan.id == selected) {
                                selected = plan.id
                            }
                        }
                    }
                    .redacted(reason: store.isLoadingPlans && store.plans.isEmpty ? .placeholder : [])
                }
                PremiumFeatures()
                links
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .background {
            LinearGradient(colors: [Theme.wash, Theme.background], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
        // The X sits in a bar on the wash, so scrolled content never runs under the clock.
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.cardButton - Theme.Spacing.xs, height: Theme.Size.cardButton - Theme.Spacing.xs)
                        .background(Theme.surface.opacity(0.8), in: .circle)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Close")
                Spacer()
            }
            .padding(.leading, Theme.Spacing.xs)
            .background(Theme.wash)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { cta }
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.error, trigger: error) { _, new in new != nil }
        .noticeAlert($notice)
        .alert("Purchase failed", isPresented: Binding(isPresented: $error)) {
            Button("OK", role: .cancel) { error = nil }
        } message: {
            Text(error ?? "")
        }
    }

    private var hero: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image("art-paywall")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.illustrationSmall)
                .accessibilityHidden(true)
            Text(PaywallConfig.headline)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(PaywallConfig.subheadline)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var proof: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.md) { proofItems }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) { proofItems }
        }
    }

    private var proofItems: some View {
        ForEach(PaywallConfig.proof, id: \.self) { line in
            Label(line, systemImage: "checkmark.circle.fill")
                .font(Theme.Typeface.captionStrong)
                .foregroundStyle(Theme.secondary)
                .labelStyle(.titleAndIcon)
                .lineLimit(1)
        }
    }

    private var links: some View {
        HStack(spacing: Theme.Spacing.xs) {
            link("Restore") { Task { notice = await store.restore() } }
            Text("·").foregroundStyle(Theme.muted)
            link("Terms") { openURL(AppConfig.termsURL) }
            Text("·").foregroundStyle(Theme.muted)
            link("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.secondary)
        .buttonStyle(PressStyle())
        .frame(minHeight: Theme.Size.tapTarget)
        .disabled(store.isWorking)
    }

    /// A small text link with a full 44 pt target.
    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
    }

    private var cta: some View {
        let trial = selectedPlan?.trialDays != nil
        return VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: trial ? PaywallConfig.trialCTA : PaywallConfig.cta, isLoading: store.isWorking, isEnabled: !store.plans.isEmpty) {
                Task { error = await store.purchase(selected) }
            }
            Text(trial ? PaywallConfig.trialNote : PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.background)
    }
}
