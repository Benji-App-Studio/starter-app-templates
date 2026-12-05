import SwiftUI

/// The plans page: sample portraits, the headline between laurels, three benefits, two plan
/// cards side by side, and "Try It Free". The X closes it.
struct PaywallView: View {
    let onClose: () -> Void
    /// Called after a purchase or restore went through. The in-app sheet closes itself with it;
    /// after onboarding the flow swaps to the "Subscribed" page by itself and passes nil.
    var onPurchased: (() -> Void)?

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selection: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selected: Plan? { store.plan(selection) }
    private var hasTrial: Bool { selected?.trialDays != nil }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                BeforeAfterPair(pair: 1, showsBadge: false)
                    .clipShape(.rect(cornerRadius: Theme.Radius.row))
                    .frame(maxHeight: 132)
                    .dynamicTypeSize(...Theme.illustrationTypeLimit)
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "laurel.leading")
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.title)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Image(systemName: "laurel.trailing")
                }
                .foregroundStyle(Theme.ink)
                .imageScale(.large)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            IconWell(symbol: benefit.symbol, tint: benefit.tint)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(benefit.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                Text(benefit.text).font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(PaywallConfig.plansTitle)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                planCards
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CloseButton(action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.background.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                if hasTrial {
                    Label(PaywallConfig.noPaymentNow, systemImage: "checkmark")
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(Theme.ink)
                }
                PrimaryButton(title: hasTrial ? PaywallConfig.trialButton : PaywallConfig.button,
                              isLoading: store.isPurchasing, isEnabled: selected != nil && !store.isWorking, action: buy)
                    .overlay(alignment: .topTrailing) {
                        if let days = selected?.trialDays {
                            Label("\(days) days free trial", systemImage: "crown.fill")
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.gold)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.goldSoft, in: .capsule)
                                .offset(x: -Theme.Spacing.md, y: -Theme.Spacing.sm)
                                .transition(.opacity)
                        }
                    }
                    .padding(.top, Theme.Spacing.xs)
                Text(selected?.termsLine ?? " ")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .padding(.top, Theme.Spacing.xxs)
                PaywallLinks(notice: $notice)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .animation(Motion.quick, value: selection)
        }
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if store.isPurchasing {
                PreparingOverlay().transition(.opacity)
            }
        }
        .animation(Motion.quick, value: store.isPurchasing)
        .onChange(of: notice) { old, new in
            // A restore that worked: close once its message has been read.
            if old != nil, new == nil, model.entitled { onPurchased?() }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selection)
    }

    @ViewBuilder private var planCards: some View {
        if store.plansFailed && store.plans.isEmpty {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Plans couldn't load. Check your connection.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                LinkButton(title: "Try again", color: Theme.accent) { Task { await store.loadPlans() } }
            }
            .card()
        } else {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
                : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.sm))
            layout {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    let plan = store.plan(config.id)
                    PlanCard(plan: plan ?? .placeholder(for: config),
                             savings: plan?.percentOff(comparedTo: store.plan(.weekly)),
                             isSelected: selection == config.id) { selection = config.id }
                        .redacted(reason: plan == nil ? .placeholder : [])
                        .disabled(plan == nil)
                }
            }
            .padding(.top, Theme.Spacing.xs)
        }
    }

    private func buy() {
        Task {
            if let message = await store.purchase(selection) {
                notice = Notice(title: "Purchase failed", message: message)
            } else if model.entitled {
                onPurchased?()
            }
        }
    }
}
