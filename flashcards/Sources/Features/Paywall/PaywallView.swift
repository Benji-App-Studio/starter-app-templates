import SwiftUI

/// The soft paywall: a close button, Restore, three plans. Shown once after onboarding and from
/// every Pro lock. With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard
/// paywall is shown instead.
struct PaywallView: View {
    @Environment(PurchaseStore.self) private var store
    let onClose: () -> Void

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            CustomPaywall(onClose: onClose)
        }
    }
}

private struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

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
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    Image("art-mark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .accessibilityHidden(true)
                    Text("\(AppConfig.name) \(PaywallConfig.headline)")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Image(systemName: benefit.symbol)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 36, height: 36)
                                .background(Theme.accentSoft, in: .rect(cornerRadius: 10))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(benefit.title).font(Theme.Typeface.headline)
                                Text(benefit.detail).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                            }
                            .foregroundStyle(Theme.ink)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: Theme.Spacing.sm) {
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
        .background(Theme.background)
        .safeAreaInset(edge: .top) {
            HStack {
                Button("Close", systemImage: "xmark", action: onClose)
                    .labelStyle(.iconOnly)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
                Spacer()
                Button("Restore") { Task { notice = await store.restore() } }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: Theme.Size.tap)
                    .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                    Task {
                        if let message = await store.purchase(selected) {
                            notice = Notice(title: "Purchase failed", message: message)
                        }
                    }
                }
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.lg) {
                    Button("Terms") { openURL(AppConfig.termsURL) }
                    Button("Privacy") { openURL(AppConfig.privacyURL) }
                }
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.tap)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .noticeAlert($notice)
        .sensoryFeedback(trigger: selected) { _, _ in model.hapticsOn ? .selection : nil }
    }
}

private struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    private var detail: String {
        switch plan.id {
        case .monthly: "Billed monthly"
        case .yearly: plan.displayPricePerMonth.map { "\($0) a month, billed yearly" } ?? "Billed yearly"
        case .lifetime: "Pay once, keep forever"
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title).font(Theme.Typeface.headline)
                        if let days = plan.trialDays {
                            Text("\(days)-DAY FREE TRIAL")
                                .font(Theme.Typeface.micro)
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Theme.accent, in: .capsule)
                        }
                    }
                    Text(detail)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                    if let savingsPercent {
                        Text("Save \(savingsPercent)%")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.success)
                    }
                }
                Spacer(minLength: Theme.Spacing.sm)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(plan.displayPrice)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .monospacedDigit()
                    Text(plan.periodLabel)
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(isSelected ? Theme.accentSoft : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
