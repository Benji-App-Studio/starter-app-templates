import SwiftUI

/// Hero, benefits, the free-access switch, two plan cards and one button. "Other plans" compares
/// Pro with staying on Free.
struct CustomPaywall: View {
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = PaywallConfig.defaultPlan
    @State private var freeAccess = true
    @State private var notice: Notice?
    @State private var success: Notice?
    @State private var showsSuccess = false
    @State private var showsOtherPlans = false

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }
    /// The trial applies unless the person switched free access off.
    private var usesTrial: Bool { freeAccess || !store.offersTrialChoice }
    private var trialDays: Int? { usesTrial ? selectedPlan?.trialDays : nil }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image("paywall-books")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: Theme.Size.paywallHero)
                    .accessibilityHidden(true)
                VStack(spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                if store.offersTrialChoice {
                    FreeAccessRow(isOn: $freeAccess, trialDays: selectedPlan?.trialDays)
                }
                plans
                Button("Other plans") { showsOtherPlans = true }
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .underline()
                    .frame(minHeight: Theme.Size.tap)
                benefits
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background {
            LinearGradient(colors: [Theme.paywallTop, Theme.paywallBottom], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
        }
        .safeAreaInset(edge: .top) {
            topBar.background(Theme.paywallTop.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom) { footer }
        .noticeAlert($notice)
        .alert(success?.title ?? "", isPresented: $showsSuccess, presenting: success) { _ in
            Button("Start drawing") {
                success = nil
                onClose()
            }
        } message: { notice in
            Text(notice.message)
        }
        .sheet(isPresented: $showsOtherPlans) {
            OtherPlansSheet(freeAccess: usesTrial, onPurchase: purchase, onContinueFree: {
                showsOtherPlans = false
                onClose()
            })
            .dynamicTypeSize(...Theme.typeLimit)
        }
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.selection, trigger: freeAccess)
        .sensoryFeedback(.success, trigger: showsSuccess) { _, new in new }
        .animation(reduceMotion ? nil : Motion.step, value: freeAccess)
    }

    private var topBar: some View {
        HStack {
            Button("Already purchased?") { restore() }
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.tap)
                .disabled(store.isWorking)
            Spacer()
            CircleButton(systemImage: "xmark", label: "Close", action: onClose)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, Theme.Spacing.xs)
    }

    /// What Pro adds, under the plans so the plans and the button share the first screen.
    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(PaywallConfig.benefitsTitle)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(PaywallConfig.benefits) { benefit in
                Label {
                    Text(benefit.text)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: benefit.symbol)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 32, height: 32)
                        .background(Theme.raised, in: .circle)
                }
                .font(Theme.Typeface.callout)
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    @ViewBuilder
    private var plans: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if store.plans.isEmpty {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    PlanCard(plan: .placeholder(for: config), badge: config.badge, usesTrial: false, isSelected: config.id == selected) {}
                        .redacted(reason: .placeholder)
                        .disabled(true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Loading plans")
            } else {
                if usesTrial, let days = selectedPlan?.trialDays {
                    DueTodayRow(days: days, currencyCode: selectedPlan?.currencyCode ?? "USD")
                        .transition(.opacity)
                }
                ForEach(store.plans) { plan in
                    PlanCard(
                        plan: plan,
                        badge: PaywallConfig.plans.first { $0.id == plan.id }?.badge,
                        usesTrial: usesTrial,
                        isSelected: plan.id == selected
                    ) {
                        selected = plan.id
                    }
                }
            }
        }
        .animation(Motion.step, value: store.plans.isEmpty)
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: trialDays != nil ? "Try for free" : "Continue", isLoading: store.isWorking, isEnabled: selectedPlan != nil) {
                purchase(selected, withTrial: usesTrial)
            }
            Text(footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            HStack(spacing: Theme.Spacing.lg) {
                Button("Terms") { openURL(AppConfig.termsURL) }
                Button("Privacy") { openURL(AppConfig.privacyURL) }
                Button("Restore") { restore() }
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .frame(minHeight: 32)
            .disabled(store.isWorking)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.paywallBottom)
    }

    private var footnote: String {
        guard let days = trialDays, let plan = selectedPlan else { return PaywallConfig.footnote }
        return "\(days) days free, then \(plan.displayPrice)/\(plan.period). \(PaywallConfig.footnote)"
    }

    private func purchase(_ plan: PlanID, withTrial: Bool) {
        Task {
            switch await store.purchase(plan, withTrial: withTrial) {
            case .purchased:
                showsOtherPlans = false
                success = Notice(title: PaywallConfig.successTitle, message: PaywallConfig.successMessage)
                showsSuccess = true
            case .cancelled:
                break
            case .failed(let message):
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        Task {
            let result = await store.restore()
            if model.entitled {
                success = result
                showsSuccess = true
            } else {
                notice = result
            }
        }
    }
}
