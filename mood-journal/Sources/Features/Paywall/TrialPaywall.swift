import SwiftUI

/// The reference app's single-plan trial paywall: Skip and Restore on top, the two Pips, "Try N days
/// then $X/week", the reassurance lines and a personal button. Every number comes from the plan.
struct TrialPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var notice: Notice?
    @State private var appeared = false
    let close: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                QuietButton(title: "Skip", action: close)
                Spacer()
                QuietButton(title: "Restore", action: restore)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Image("pip-pair")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 280)
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared || reduceMotion ? 0 : Motion.rise * 2)
                        .accessibilityHidden(true)
                    Text("Unlock every test, quiz and insight")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    offer
                        .opacity(appeared ? 1 : 0)
                    VStack(spacing: Theme.Spacing.xs) {
                        Label(PaywallConfig.noCommitment, systemImage: "checkmark.circle.fill")
                            .foregroundStyle(Theme.ink)
                        Label(PaywallConfig.secured, systemImage: "lock.shield.fill")
                            .foregroundStyle(Theme.secondary)
                    }
                    .font(Theme.Typeface.callout)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "\(model.displayName), Accept Free Trial", isLoading: store.isWorking,
                              isEnabled: plan != nil && !store.isLoadingPlans, action: purchase)
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.tiny)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.md) {
                    Link("Privacy Policy", destination: AppConfig.privacyURL)
                    Text("&").foregroundStyle(Theme.secondary)
                    Link("Terms of Use", destination: AppConfig.termsURL)
                }
                .font(Theme.Typeface.caption)
                .tint(Theme.secondary)
                .frame(minHeight: Theme.Size.tapTarget)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .paperBackground()
        .noticeAlert($notice)
        .onAppear {
            withAnimation(Motion.respecting(reduceMotion, Motion.screen)) { appeared = true }
        }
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
                Group {
                    if let days = shown.trialDays, days > 0 {
                        Text("**Try \(days) days**, then \(shown.displayPrice)/\(shown.period)")
                    } else {
                        Text("\(shown.displayPrice)/\(shown.period)")
                    }
                }
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.Tint.sun, in: .capsule)
                .redacted(reason: plan == nil ? .placeholder : [])
            }
        }
    }

    private func purchase() {
        guard let plan else { return }
        Task {
            if let message = await store.purchase(plan.id) {
                notice = Notice(title: "Purchase failed", message: message)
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
