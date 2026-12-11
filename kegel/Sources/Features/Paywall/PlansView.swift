import SwiftUI

/// The soft paywall: two plans priced per day, the journey chart, what's in the plan, Free against
/// Premium and why it works. No trial. The X appears after a moment and leads to the offer.
struct PlansView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsClose = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                StepHeader(title: PaywallConfig.headline, subtitle: PaywallConfig.subheadline)
                plans
                JourneyChart()
                WaitingSection()
                ComparisonTable()
                why
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.faint)
                LegalLinks(onRestore: restore)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Size.tapTarget)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .background(Theme.background.ignoresSafeArea())
        .overlay(alignment: .topTrailing) { closeButton }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Continue", isLoading: store.isWorking, isEnabled: store.plan(selected) != nil,
                          action: purchase)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .task {
            try? await Task.sleep(for: Motion.closeDelay)
            withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) { showsClose = true }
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
                    PlanCard(plan: plan, badge: config.badge, isSelected: selected == config.id) {
                        selected = config.id
                    }
                    .redacted(reason: store.plan(config.id) == nil ? .placeholder : [])
                }
            }
        }
    }

    private var why: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Why \(AppConfig.name)")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.ink)
            ForEach([
                ("figure.mind.and.body", "A well-known method", "Pelvic floor training, done properly, with a guide that shows you when to squeeze."),
                ("lock.shield", "Private by design", "No account, nothing uploaded. Your answers and sessions stay on this phone."),
                ("clock", "Minutes, not hours", "Each session takes a minute or two, wherever you are."),
            ], id: \.1) { item in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: item.0)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.small))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(item.1)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(item.2)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .card(padding: Theme.Spacing.lg)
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
        .padding(.trailing, Theme.Spacing.sm)
        .opacity(showsClose ? 1 : 0)
        .disabled(!showsClose)
        .accessibilityLabel("Close")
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
