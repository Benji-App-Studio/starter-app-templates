import SwiftUI

/// Nestling's own plans screen: the nest mark, what a subscription keeps, two plans and the legal links.
struct CustomPlans: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var appeared = false

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var ctaTitle: String {
        if model.trialStartedAt == nil, let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return "Subscribe"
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
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                ArtIcon(name: "art-mark", size: 96)
                    .frame(maxWidth: .infinity)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared || reduceMotion ? 0 : 12)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .lineSpacing(3)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        IconLine(text: benefit.text) {
                            Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }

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
                            PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil, isSelected: plan.id == selected) {
                                selected = plan.id
                            }
                        }
                    }
                }
                .animation(Motion.step, value: store.plans.isEmpty)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: 32, height: 32)
                    .background(Theme.raised, in: .circle)
                    .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            }
            .accessibilityLabel("Close")
            .padding(Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil,
                              fill: Theme.apricot, foreground: Theme.onApricot) {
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
                    footerLink("Restore") { Task { notice = await store.restore() } }
                    footerLink("Terms") { openURL(AppConfig.termsURL) }
                    footerLink("Privacy") { openURL(AppConfig.privacyURL) }
                }
                .disabled(store.isWorking)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .onAppear { withAnimation(Motion.step) { appeared = true } }
    }

    private func footerLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.minTap)
                .contentShape(.rect)
        }
    }
}
