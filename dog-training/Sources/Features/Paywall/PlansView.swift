import SwiftUI

/// The plans page: Biscuit asks nicely over a two-by-two grid with a per-day price and what's included, then
/// the button with Restore, Terms and Privacy under it. The X closes it (soft paywall). After a purchase the
/// same page says thank you.
struct PlansView: View {
    /// Closes the page: from the X, or after the thank-you.
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selection: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var isThanking = false

    private var columns: [GridItem] {
        let count = typeSize.isAccessibilitySize ? 1 : 2
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: count)
    }

    /// Grey tiles until the store answers, then only the plans it has.
    private var configs: [PlanConfig] {
        store.plans.isEmpty ? PaywallConfig.plans : PaywallConfig.plans.filter { store.plan($0.id) != nil }
    }

    private var selectedPlan: Plan? { store.plan(selection) }

    var body: some View {
        ReaderLayout(scene: .home, place: isThanking ? 0.62 : 0.36, pose: isThanking ? .celebrate : .sitPretty, page: isThanking,
                     isBig: isThanking, fraction: isThanking ? nil : 0.235) {
            HStack {
                if !isThanking { CloseButton(action: onClose) }
                Spacer()
            }
        } prop: {
            if isThanking { ConfettiView() }
        } words: {
            if isThanking {
                ReaderWords(title: "You're all set", text: "Every course, command and sound is open for \(model.dog.name).", centered: true) { EmptyView() }
            } else {
                offer
            }
        } foot: {
            if isThanking {
                PrimaryButton(title: "Let's go", action: onClose)
            } else {
                if let selectedPlan {
                    Text(selectedPlan.billingLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.interpolate)
                        .motion(Motion.quick, value: selection)
                }
                PrimaryButton(title: selectedPlan?.hasTrial == true ? "Start free trial" : "Continue",
                              isLoading: store.isPurchasing, isEnabled: selectedPlan != nil && !store.isRestoring, action: buy)
                PaywallLinks(notice: $notice)
            }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selection)
        .onChange(of: store.plans, initial: true) { _, plans in
            if let first = plans.first, store.plan(selection) == nil { selection = first.id }
        }
        .onChange(of: model.entitled) { _, isOn in
            guard isOn else { return }
            withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { isThanking = true }
        }
    }

    private var offer: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(PaywallConfig.headline.replacing("{name}", with: model.dog.name))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                planGrid
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Image(systemName: benefit.symbol)
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.icon)
                                .accessibilityHidden(true)
                            Text(benefit.text)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                        }
                    }
                }
                .card(padding: Theme.Spacing.lg)
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder private var planGrid: some View {
        if store.plansFailed && store.plans.isEmpty && !store.isLoadingPlans {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Plans couldn't load. Check your connection.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                LinkButton(title: "Try again", color: Theme.accent) { Task { await store.loadPlans() } }
            }
            .card()
        } else {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(configs, id: \.id) { config in
                    let plan = store.plan(config.id) ?? Plan.placeholder(for: config)
                    PlanTile(plan: plan, isSelected: selection == config.id) { selection = config.id }
                        .redacted(reason: store.plan(config.id) == nil ? .placeholder : [])
                        .disabled(store.plan(config.id) == nil)
                }
            }
        }
    }

    private func buy() {
        Task {
            notice = await store.purchase(selection)
        }
    }
}
