import SwiftUI

/// The app's own plans screen: the nest and what a subscription keeps, then the two plans
/// pinned over the button, so the price is always in view.
struct CustomPlans: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var woven = 0.0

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
        VStack(spacing: 0) {
            SheetHeader(title: "", symbol: "xmark", label: "Close", action: { dismiss() }) {
                footerLink("Restore") { Task { notice = await store.restore() } }
                    .disabled(store.isWorking)
            }
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    NestDial(woven: woven)
                        .background { NestBowl(scene: .awake).scaleEffect(NestDial.bowl + 0.03) }
                        .frame(maxWidth: 148)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text(PaywallConfig.headline)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(PaywallConfig.subheadline)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.secondary)
                            .lineSpacing(2)
                    }
                    .multilineTextAlignment(.center)
                    FormGroup {
                        ForEach(PaywallConfig.benefits) { BenefitRow(benefit: $0) }
                    }
                    if typeSize.isAccessibilitySize { plans }
                }
                .frame(maxWidth: Theme.Size.reading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .overlay(alignment: .top) { PageEdge() }
            footer
        }
        .background(Theme.background)
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.success, trigger: model.entitled) { _, new in new }
        .onAppear { withAnimation(Motion.reduced(Motion.nest, reduceMotion: reduceMotion)) { woven = 1 } }
    }

    private var plans: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
        return layout {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if store.plans.isEmpty {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanCard(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                ForEach(store.plans) { plan in
                    PlanCard(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil, isSelected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            // With very large text they scroll with the page, so the button keeps its place.
            if !typeSize.isAccessibilitySize { plans.padding(.bottom, Theme.Spacing.xxs) }
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil,
                          fill: Theme.apricot, foreground: Theme.onApricot) {
                Task { notice = await store.purchase(selected) }
            }
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: Theme.Spacing.xl) {
                footerLink("Terms") { openURL(AppConfig.termsURL) }
                footerLink("Privacy") { openURL(AppConfig.privacyURL) }
            }
        }
        .frame(maxWidth: Theme.Size.reading)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background, ignoresSafeAreaEdges: .bottom)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func footerLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
