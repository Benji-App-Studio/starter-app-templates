import SwiftUI

/// "Design your trial": what the app holds, a short review, two trial choices and one button.
/// The button and the small print are pinned at the bottom; at the largest text sizes they join
/// the scrolling page so nothing is squeezed.
struct CustomPaywall: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var isRestoring = false

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }
    private var footerScrolls: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)

                ProofRow()

                VStack(spacing: Theme.Spacing.xs) {
                    Text("“\(PaywallConfig.review.text)”")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                    Text("— \(PaywallConfig.review.author)")
                        .font(Theme.Typeface.callout.italic())
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)

                options
                if footerScrolls { footer }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Size.tap + Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .overlay(alignment: .topTrailing) {
            CircleButton(systemImage: "xmark", label: "Close", action: onClose)
                .padding(.trailing, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.xs)
        }
        .safeAreaInset(edge: .bottom) {
            if !footerScrolls {
                footer
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .background(Theme.background)
            }
        }
        .task {
            if store.plans.isEmpty { await store.loadPlans() }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    // MARK: Pieces

    private var options: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if store.plans.isEmpty {
                // Same cards, redacted, so nothing moves when the prices arrive.
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    TrialOptionCard(title: config.title, subtitle: "$0.00 for 7 days", isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(store.plans) { plan in
                    TrialOptionCard(title: title(for: plan), subtitle: subtitle(for: plan), isSelected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
        }
        .animation(Motion.step, value: store.plans.isEmpty)
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(dueNote)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            PillButton(title: ctaTitle, isLoading: store.isWorking && !isRestoring, isEnabled: selectedPlan != nil && !isRestoring, expands: false, minWidth: Theme.Size.widePill, action: purchase)
            Text(priceLine)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) { links }
                VStack(spacing: 0) { links }
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .disabled(store.isWorking)
        }
        .animation(Motion.quick, value: selected)
    }

    @ViewBuilder private var links: some View {
        TextButton(title: "Terms of Use", font: Theme.Typeface.caption, tone: Theme.secondary) { openURL(AppConfig.termsURL) }
        TextButton(title: isRestoring ? "Restoring…" : "Restore Purchase", font: Theme.Typeface.caption, tone: Theme.secondary, action: restore)
        TextButton(title: "Privacy Policy", font: Theme.Typeface.caption, tone: Theme.secondary) { openURL(AppConfig.privacyURL) }
    }

    // MARK: Wording, all read from the plan so the mock and the store agree

    private func title(for plan: Plan) -> String {
        guard let days = plan.introDays else { return plan.title }
        return plan.trialDays != nil ? "Free" : "\(days) day trial"
    }

    private func subtitle(for plan: Plan) -> String {
        guard let days = plan.introDays else { return "\(plan.displayPrice) per \(plan.period)" }
        return plan.trialDays != nil ? "\(days)-day trial" : plan.displayIntroPrice ?? plan.displayPrice
    }

    private var ctaTitle: String {
        guard let plan = selectedPlan, let days = plan.introDays, let price = plan.displayIntroPrice else { return "Continue" }
        return "Redeem \(days) days for \(price)"
    }

    private var dueNote: String {
        guard let plan = selectedPlan else { return " " }
        if plan.trialDays != nil { return PaywallConfig.freeNote }
        if let price = plan.displayIntroPrice { return "\(price) due today" }
        return "\(plan.displayPrice) due today"
    }

    private var priceLine: String {
        guard let plan = selectedPlan else { return PaywallConfig.cancelNote }
        let after = "\(plan.displayPrice) per \(plan.period)"
        if let days = plan.introDays, let price = plan.displayIntroPrice {
            return "\(days) days for \(price), then \(after). \(PaywallConfig.cancelNote)"
        }
        return "\(after). \(PaywallConfig.cancelNote)"
    }

    private func purchase() {
        guard let plan = selectedPlan else { return }
        // Set before the purchase so the root keeps this screen up for the trial timeline.
        model.pendingTrialDays = plan.introDays ?? 0
        Task {
            let message = await store.purchase(plan.id)
            if !model.entitled { model.pendingTrialDays = 0 }
            if let message {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        isRestoring = true
        Task {
            notice = await store.restore()
            isRestoring = false
        }
    }
}
