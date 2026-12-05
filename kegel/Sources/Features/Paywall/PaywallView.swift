import SwiftUI

/// The hard paywall: no close button and no way past it except a purchase or a restore.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown.
struct PaywallView: View {
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
        } else {
            CustomPaywall()
        }
    }
}

private struct CustomPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return "Continue"
    }

    private var savingsPercent: Int? {
        guard let weekly = store.plans.first(where: { $0.id == .weekly }),
              let yearly = store.plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        Label {
                            Text(benefit.text).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }

                VStack(spacing: Theme.Spacing.sm) {
                    if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                        PlansUnavailable { Task { await store.loadPlans() } }
                    } else if store.plans.isEmpty {
                        // Same rows, redacted, so nothing moves when the prices arrive.
                        ForEach(PaywallConfig.plans, id: \.id) { config in
                            PlanRow(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                                .redacted(reason: .placeholder)
                                .disabled(true)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Loading plans")
                    } else {
                        ForEach(store.plans) { plan in
                            PlanRow(
                                plan: plan,
                                savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                isSelected: plan.id == selected
                            ) {
                                selected = plan.id
                            }
                        }
                    }
                }
                .animation(Motion.step, value: store.plans.isEmpty)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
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
                    Button("Restore") { Task { notice = await store.restore() } }
                    Button("Terms") { openURL(AppConfig.termsURL) }
                    Button("Privacy") { openURL(AppConfig.privacyURL) }
                }
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.md)
            .background(Theme.background)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }
}

private struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(plan.title).font(Theme.Typeface.headline)
                        if let savingsPercent {
                            Text("Save \(savingsPercent)%")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    Text(plan.id == .yearly ? "\(plan.displayPricePerWeek) a week" : "Billed weekly")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                Spacer(minLength: Theme.Spacing.sm)
                Text("\(plan.displayPrice) / \(plan.period)")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
