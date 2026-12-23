import SwiftUI

/// The built-in paywall: benefits, three plan rows and a pinned call to action.
struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    /// The benefit icon column grows with the text so the titles keep one edge.
    @ScaledMetric(relativeTo: .title3) private var benefitIcon: CGFloat = 28

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Try \(days) days free" }
        return "Continue"
    }

    private var savingsPercent: Int? {
        guard let monthly = store.plans.first(where: { $0.id == .monthly }),
              let yearly = store.plans.first(where: { $0.id == .yearly })?.pricePerMonth,
              monthly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly / monthly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image("art-mark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 44, height: 44)
                        .accessibilityHidden(true)
                    Text("\(Text(AppConfig.name).foregroundStyle(Theme.ink)) \(Text(PaywallConfig.headline).foregroundStyle(Theme.accent).italic())")
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, Theme.Spacing.xs)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Image(systemName: benefit.symbol)
                                .font(.title3)
                                .foregroundStyle(Theme.accent)
                                .frame(width: benefitIcon)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(benefit.title)
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(Theme.ink)
                                Text(benefit.detail)
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Theme.Spacing.xs)

                VStack(spacing: Theme.Spacing.xxs) {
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
                            PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                    isSelected: plan.id == selected) {
                                selected = plan.id
                            }
                        }
                    }
                }
                .animation(Motion.step, value: store.plans.isEmpty)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.surface)
        .safeAreaInset(edge: .top) {
            HStack {
                Button { onClose() } label: {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                Spacer()
                Button { Task { notice = await store.restore() } } label: {
                    Text("Restore")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.secondary)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                    .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.surface)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                    Task {
                        if let message = await store.purchase(selected) {
                            notice = Notice(title: "Purchase failed", message: message)
                        }
                    }
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Theme.Spacing.md) { footnote; legalLinks }
                    VStack(spacing: 0) { footnote; legalLinks }
                }
                .multilineTextAlignment(.center)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.surface)
            // Pinned over the benefits and plans: past this size it would cover most of the screen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .noticeAlert($notice)
        .sensoryFeedback(trigger: selected) { _, _ in model.hapticsOn ? .selection : nil }
    }

    private var footnote: some View {
        Text(PaywallConfig.footnote)
            .foregroundStyle(Theme.muted)
    }

    private var legalLinks: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button { openURL(AppConfig.termsURL) } label: {
                Text("Terms")
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            Button { openURL(AppConfig.privacyURL) } label: {
                Text("Privacy")
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
        }
    }
}
