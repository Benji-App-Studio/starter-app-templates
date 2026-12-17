import SwiftUI

/// The soft paywall: a short banner with the character and a sun, three plans priced per month,
/// a turning list of what Plus adds and the legal lines. The X fades in top left after a moment and always lets you in.
struct PlansView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsClose = false

    private var selectedConfig: PlanConfig? {
        PaywallConfig.plans.first { $0.id == selected }
    }

    private var buttonTitle: String {
        guard let trial = selectedConfig?.trialDays, trial > 0 else { return "Continue" }
        return "Start \(trial)-day free trial"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                hero
                plans
                FeatureCarousel(features: PaywallConfig.features)
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.faint)
                    .fixedSize(horizontal: false, vertical: true)
                LegalLinks(onRestore: restore)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Size.tapTarget)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background.ignoresSafeArea())
        .overlay(alignment: .topLeading) { closeButton }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: buttonTitle, isLoading: store.isWorking, isEnabled: store.plan(selected) != nil,
                          action: purchase)
                .contentTransition(.opacity)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .task {
            try? await Task.sleep(for: Motion.closeDelay)
            withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { showsClose = true }
        }
    }

    /// The character and the badge share a short banner so all three plans sit above the button;
    /// at accessibility sizes the art drops away and the words take the width.
    private var hero: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if !typeSize.isAccessibilitySize {
                HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Hushday Plus")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onWarm)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.warm, in: .capsule)
                        Text(PaywallConfig.headline)
                            .font(Theme.Typeface.title2)
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, Theme.Spacing.md)
                    .padding(.leading, Theme.Spacing.md)
                    Spacer(minLength: 0)
                    Image(decorative: "pose-sun")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.paywallArt, height: Theme.Size.paywallArt)
                        .padding(.trailing, Theme.Spacing.xs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.stage, in: .rect(cornerRadius: Theme.Radius.card))
                Text(PaywallConfig.subheadline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Hushday Plus")
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(Theme.onWarm)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.warm, in: .capsule)
                StepHeader(title: PaywallConfig.headline, subtitle: PaywallConfig.subheadline)
            }
        }
    }

    @ViewBuilder
    private var plans: some View {
        if store.plansFailed && store.plans.isEmpty {
            PlansUnavailable { Task { await store.loadPlans() } }
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    let plan = store.plan(config.id) ?? .placeholder(for: config)
                    PlanCard(plan: plan, config: config, isSelected: selected == config.id) {
                        selected = config.id
                    }
                    .redacted(reason: store.plan(config.id) == nil ? .placeholder : [])
                }
            }
        }
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.well, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .padding(.leading, Theme.Spacing.sm)
        .opacity(showsClose ? 1 : 0)
        .disabled(!showsClose)
        .accessibilityLabel("Close")
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            } else if model.entitled {
                model.showsPlusWelcome = true
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
