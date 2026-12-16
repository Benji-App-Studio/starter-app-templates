import SwiftUI

/// The plans page: sample portraits edge to edge, then the page rising over them with the
/// headline between laurels, three benefits, two plan cards side by side, and "Try It Free".
/// The X closes it.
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
    private var isLargeType: Bool { typeSize > .xLarge }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // The sample portraits run edge to edge under the status bar, and the page rises
                // over their lower edge like a sheet.
                BeforeAfterPair(pair: 1, showsBadge: false, height: Theme.Size.paywallHero + Theme.Radius.sheet, tagLift: Theme.Radius.sheet)
                    .dynamicTypeSize(...Theme.illustrationTypeLimit)
                VStack(spacing: Theme.Spacing.lg) {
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
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        ForEach(PaywallConfig.benefits) { benefit in
                            HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                                IconWell(symbol: benefit.symbol, art: benefit.icon, tint: benefit.tint, size: Theme.Size.benefitIcon)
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
                    VStack(spacing: Theme.Spacing.sm) {
                        Text(PaywallConfig.plansTitle)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        planCards
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.lg)
                .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
                .padding(.top, -Theme.Radius.sheet)
            }
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .topLeading) {
            CloseButton(action: onClose)
                .background(Theme.surface.opacity(0.85), in: .circle)
                .padding(.horizontal, Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                if hasTrial {
                    Label(PaywallConfig.noPaymentNow, systemImage: "checkmark")
                        .font(Theme.Typeface.caption.weight(.medium))
                        .foregroundStyle(Theme.ink)
                }
                // At large text sizes the tag would cover the button's title, so it takes its own row.
                if isLargeType, let days = selected?.trialDays {
                    TrialTag(days: days)
                }
                PrimaryButton(title: hasTrial ? PaywallConfig.trialButton : PaywallConfig.button,
                              isLoading: store.isPurchasing, isEnabled: selected != nil && !store.isWorking, action: buy)
                    .overlay(alignment: .topTrailing) {
                        if !isLargeType, let days = selected?.trialDays {
                            TrialTag(days: days)
                                .offset(x: -Theme.Spacing.md, y: -Theme.Spacing.sm)
                                .transition(.opacity)
                        }
                    }
                    .padding(.top, Theme.Spacing.sm)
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
