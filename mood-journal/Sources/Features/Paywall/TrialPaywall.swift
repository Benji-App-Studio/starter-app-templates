import SwiftUI

/// The single-plan trial paywall: Skip and Restore on top, the two Pips, "Try N days
/// then $X/week", what it opens and a personal button. Every number comes from the plan.
struct TrialPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var notice: Notice?
    @State private var appeared = false
    let close: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                corner("Skip", action: close)
                Spacer()
                corner("Restore", action: restore)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Image("pip-pair")
                        .resizable()
                        .scaledToFit()
                        .containerRelativeFrame(.vertical) { height, _ in
                            typeSize.isAccessibilitySize ? Theme.Size.paywallArtLow : min(max(height - Theme.Size.paywallWords, Theme.Size.paywallArtLow), Theme.Size.paywallArt)
                        }
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared || reduceMotion ? 0 : Motion.rise * 2)
                        .padding(.top, Theme.Spacing.section)
                        .accessibilityHidden(true)
                    offer
                        .opacity(appeared ? 1 : 0)
                    Text(PaywallConfig.noCommitment)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.secondary)
                    benefits
                        .opacity(appeared ? 1 : 0)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: Theme.Spacing.sm) {
                Label(PaywallConfig.secured, systemImage: "apple.logo")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.plum)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.plumTint, in: .capsule)
                PrimaryButton(title: buttonTitle, isLoading: store.isWorking,
                              isEnabled: plan != nil && !store.isLoadingPlans, halo: true, action: purchase)
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.tiny.weight(.regular))
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.xxs) {
                    Link("Privacy Policy", destination: AppConfig.privacyURL).underline()
                    Text("&").foregroundStyle(Theme.secondary)
                    Link("Terms of Use", destination: AppConfig.termsURL).underline()
                }
                .font(Theme.Typeface.caption)
                .tint(Theme.secondary)
                .frame(minHeight: Theme.Size.tapTarget - 8)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .dynamicTypeSize(...Theme.Size.fixedPageType)
        }
        .dynamicTypeSize(...Theme.Size.pinnedPageType)
        .background(alignment: .bottom) { CloudFooter() }
        .background {
            LinearGradient(colors: [Theme.Tint.sun.opacity(0.7), Theme.plumTint.opacity(0.6), Theme.paper],
                           startPoint: .topLeading, endPoint: .center)
                .ignoresSafeArea()
        }
        .paperBackground()
        .noticeAlert($notice)
        .onAppear {
            withAnimation(Motion.respecting(reduceMotion, Motion.screen)) { appeared = true }
        }
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits, id: \.text) { benefit in
                Label {
                    Text(benefit.text)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: benefit.symbol)
                        .foregroundStyle(Theme.plum)
                        .frame(width: Theme.Spacing.xl)
                }
            }
        }
        .font(Theme.Typeface.callout)
        .padding(.top, Theme.Spacing.xs)
    }

    /// Skip and Restore: small and quiet in the top corners.
    private func corner(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
            .padding(.horizontal, Theme.Spacing.xs)
    }

    private var buttonTitle: String {
        "\(model.displayName),\n\(TrialInfo.days(store) > 0 ? "Accept Free Trial" : "Subscribe")"
    }

    private var plan: Plan? {
        store.plans.first { $0.id == PaywallConfig.defaultPlan } ?? store.plans.first
    }

    @ViewBuilder
    private var offer: some View {
        if store.plansFailed && !store.isLoadingPlans {
            PlansUnavailable { Task { await store.loadPlans() } }
        } else {
            let shown = plan ?? PaywallConfig.plans.first.map(Plan.placeholder)
            if let shown {
                HStack(spacing: Theme.Spacing.xs) {
                    if let days = shown.trialDays, days > 0 {
                        Text("Try \(days) days")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.plum)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs - 2)
                            .background(Theme.plumTint, in: .rect(cornerRadius: Theme.Radius.small - 4))
                        Text("then \(shown.displayPrice)/\(shown.period)")
                    } else {
                        Text("\(shown.displayPrice)/\(shown.period)")
                    }
                }
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
                .accessibilityElement(children: .combine)
                .redacted(reason: plan == nil ? .placeholder : [])
            }
        }
    }

    private func purchase() {
        guard let plan else { return }
        Task {
            if let message = await store.purchase(plan.id) {
                notice = Notice(title: "Not unlocked yet", message: message)
            } else if model.entitled {
                close()
            }
        }
    }

    private func restore() {
        Task {
            notice = await store.restore()
            if model.entitled { close() }
        }
    }
}
