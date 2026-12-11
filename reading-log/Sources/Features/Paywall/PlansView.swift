import SwiftUI

/// The soft paywall, in the reference's order: headline with a close button, the feature
/// carousel, a proof row, notes, the Free / PRO table, then three plans, the price in words, Buy
/// and the legal links pinned at the bottom.
struct PlansView: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var entered = false

    private var visiblePlans: [Plan] { PaywallConfig.plans.compactMap { store.plan($0.id) } }
    private var selectedPlan: Plan? { store.plan(selected) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .accessibilityAddTraits(.isHeader)
                FeatureCarousel()
                ProofRow()
                    .padding(.horizontal, Theme.Spacing.gutter)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("What \(AppConfig.mascotName) has noticed")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    ForEach(PaywallConfig.notes, id: \.self) { note in
                        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                            Image(systemName: "quote.opening")
                                .font(.title3)
                                .foregroundStyle(Theme.accent)
                            Text(note)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .card()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Free and PRO")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    ComparisonTable()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.bottom, Theme.Spacing.xl)
            .opacity(entered ? 1 : 0)
            .offset(y: entered || reduceMotion ? 0 : Motion.rise)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CloseButton(action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .background(Theme.background.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { purchaseBar }
        .background(Theme.background.ignoresSafeArea())
        .noticeAlert($notice)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.selection, trigger: selected)
        .onAppear {
            withAnimation(Motion.screen) { entered = true }
        }
    }

    private var purchaseBar: some View {
        VStack(spacing: Theme.Spacing.xs) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text("Choose your plan")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(selectedPlan?.months == nil ? "One payment, no renewal." : PaywallConfig.footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.opacity)
                    .animation(Motion.quick, value: selected)
            }
            .padding(.bottom, Theme.Spacing.sm)
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if visiblePlans.isEmpty {
                // Same cards, redacted, so nothing moves when the prices arrive.
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanCard(plan: .placeholder(for: config), savings: nil, isSelected: config.id == selected) {}
                    }
                }
                .redacted(reason: .placeholder)
                .disabled(true)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(visiblePlans) { plan in
                        PlanCard(
                            plan: plan,
                            savings: plan.id == .yearly ? plan.percentOff(comparedTo: store.plan(.monthly)) : nil,
                            isSelected: plan.id == selected
                        ) { selected = plan.id }
                    }
                }
            }
            Text(selectedPlan?.billingLine ?? " ")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: selected)
            PrimaryButton(title: "Buy", isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: buy)
            PaywallLinks(notice: $notice)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .background(Theme.background)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func buy() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }
}
