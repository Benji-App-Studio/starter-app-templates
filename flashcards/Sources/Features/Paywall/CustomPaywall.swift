import SwiftUI

/// The built-in paywall: a hand of boxes, why it opened, what Premium gives, the plans, and the button.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let reason: ProRequest.Reason
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    /// The benefit icon column grows with the text so the lines keep one edge.
    @ScaledMetric(relativeTo: .callout) private var benefitIcon: CGFloat = 26

    /// The prices stay in sight over the button, on small phones too. Large text needs the whole page.
    private var pinsPlans: Bool { typeSize <= .xxLarge }

    private var askedDeck: StarterDeck? {
        if case .deck(let deck) = reason { deck } else { nil }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                PaywallHero(asked: askedDeck)
                    .padding(.bottom, Theme.Spacing.md)
                VStack(spacing: Theme.Spacing.lg) {
                    Text(PaywallConfig.headline(for: reason))
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(pinsPlans ? 1 : nil)
                        .minimumScaleFactor(0.75)
                        .accessibilityAddTraits(.isHeader)
                    benefits
                    if !pinsPlans { plans }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.md)
                .frame(maxWidth: .infinity)
                .background(alignment: .top) {
                    UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.tray, topTrailingRadius: Theme.Radius.tray)
                        .fill(Theme.surface)
                        // The page stays white when it is pulled up past its end.
                        .padding(.bottom, -1_000)
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .background(Theme.today)
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .noticeAlert($notice)
        .haptic(.selection, trigger: selected)
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Label("Close", systemImage: "xmark")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            Spacer()
            Button { Task { notice = await store.restore() } } label: {
                Text("Restore")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .disabled(store.isWorking)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.xxs)
        .background(Theme.today)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits(for: reason)) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .foregroundStyle(Theme.accent)
                        .frame(width: benefitIcon)
                        .accessibilityHidden(true)
                    Text(benefit.title)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(Theme.Typeface.callout.weight(.medium))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var plans: some View {
        // Side by side, or under each other once the text is large.
        let layout = pinsPlans ? AnyLayout(HStackLayout(spacing: Theme.Spacing.xs)) : AnyLayout(VStackLayout(spacing: Theme.Spacing.sm))
        return layout {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if store.plans.isEmpty {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanTile(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(store.plans) { plan in
                    PlanTile(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil, isSelected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
        }
        .padding(.top, Theme.Spacing.xxs)
        .animation(Motion.step, value: store.plans.isEmpty)
    }

    private var footer: some View {
        let plan = store.plans.first { $0.id == selected }
        return VStack(spacing: Theme.Spacing.xxs) {
            if pinsPlans { plans.padding(.top, Theme.Spacing.xs).padding(.bottom, Theme.Spacing.xs) }
            PrimaryButton(title: plan?.trialDays.map { "Try \($0) days free" } ?? "Continue",
                          isLoading: store.isWorking, isEnabled: plan != nil) {
                Task {
                    if let message = await store.purchase(selected) {
                        notice = Notice(title: "Purchase failed", message: message)
                    }
                }
            }
            Text(plan?.terms ?? " ")
                .foregroundStyle(Theme.secondary)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: selected)
                .multilineTextAlignment(.center)
                .padding(.top, Theme.Spacing.xxs)
            HStack(spacing: Theme.Spacing.xl) {
                Link(destination: AppConfig.termsURL) { legal("Terms") }
                Link(destination: AppConfig.privacyURL) { legal("Privacy") }
            }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.surface)
        .overlay(alignment: .top) { Rectangle().fill(Theme.hairline).frame(height: 1) }
        // Pinned over the benefits and plans: past this size it would cover most of the screen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func legal(_ title: String) -> some View {
        Text(title)
            .foregroundStyle(Theme.secondary)
            .frame(minHeight: Theme.Size.tap)
            .contentShape(.rect)
    }

    private var savingsPercent: Int? {
        guard let monthly = store.plans.first(where: { $0.id == .monthly }),
              let yearly = store.plans.first(where: { $0.id == .yearly })?.pricePerMonth,
              monthly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly / monthly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }
}
