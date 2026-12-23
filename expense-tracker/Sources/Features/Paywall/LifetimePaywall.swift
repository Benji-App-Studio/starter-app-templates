import SwiftUI

/// A close button over a rose watercolour wash, the heart, an offer badge, the headline, benefits,
/// the pay-once price card, a review and CONTINUE. Restore, Terms and Privacy sit under the button.
struct LifetimePaywall: View {
    let close: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?
    @State private var beat = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var plan: Plan? {
        store.plans.first { $0.id == PaywallConfig.defaultPlan } ?? store.plans.first
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    hero
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.question)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    benefits
                    PriceCard(plan: plan, isLoading: store.isLoadingPlans, failed: store.plansFailed) {
                        Task { await store.loadPlans() }
                    }
                    if let review = PaywallConfig.reviews.first {
                        ReviewCard(review: review)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xxl)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollIndicators(.hidden)
            // CONTINUE stays pinned; the reviews fade softly beneath it instead of being cut off.
            .safeAreaBar(edge: .bottom) {
                VStack(spacing: Theme.Spacing.xs) {
                    Button(action: purchase) {
                        if store.isWorking {
                            ProgressView().tint(Theme.onAccent)
                        } else {
                            Text("Continue")
                        }
                    }
                    .buttonStyle(.solid)
                    .disabled(plan == nil || store.isWorking)

                    Text(PaywallConfig.footnote)
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                    PaywallLinks(restore: restore)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
            }
        }
        .background(alignment: .topTrailing) {
            Image(decorative: "Wash")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Theme.accent.opacity(0.45))
                .frame(width: 320)
                .scaleEffect(x: -1)
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .paperBackground()
        .overlay(alignment: .topLeading) {
            Button("Close", systemImage: "xmark", action: close)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .buttonStyle(PressStyle())
                .padding(.leading, Theme.Spacing.xs)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.error, trigger: notice?.title) { _, new in
            new == "Purchase failed" && model.haptics
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { close() }
        }
    }

    private var hero: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(decorative: "Heart")
                .resizable()
                .scaledToFit()
                .frame(height: 120)
                .keyframeAnimator(initialValue: 1.0, trigger: beat) { heart, scale in
                    heart.scaleEffect(scale)
                } keyframes: { _ in
                    CubicKeyframe(Motion.beatScale, duration: Motion.beatUp)
                    CubicKeyframe(1.0, duration: Motion.beatDown)
                }
                .onAppear { if !reduceMotion { beat = true } }
                .accessibilityHidden(true)
            if let badge = PaywallConfig.badge {
                Text(badge.uppercased())
                    .font(Theme.Typeface.caption)
                    .tracking(Theme.tracking)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs + 2)
                    .background(Theme.accent, in: .capsule)
            }
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits) { benefit in
                HStack(spacing: Theme.Spacing.sm) {
                    Text(benefit.emoji)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    Text(benefit.text)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func purchase() {
        guard let plan else { return }
        Task {
            if let message = await store.purchase(plan.id) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
