import SwiftUI

/// The soft paywall. After onboarding it can be closed (the close button fades in) and the app opens
/// in its free version; inside the app it comes back as a sheet when a locked deck, challenge or board
/// is tapped. The yearly plan's free trial is explained as a timeline with real dates.
struct PaywallView: View {
    let isSheet: Bool
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selected = PaywallConfig.defaultPlan
    @State private var showsPlans = false
    @State private var showsClose = false
    @State private var notice: Notice?
    @State private var purchased = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Backdrop()
            if store.showsDashboardPaywall {
                DashboardPaywall()
            } else {
                content
            }
            closeButton
        }
        .noticeAlert($notice)
        .sheet(isPresented: $showsPlans) {
            PlansSheet(selected: $selected) {
                showsPlans = false
                Task { await buy() }
            }
        }
        .sensoryFeedback(.success, trigger: purchased)
        .task {
            if isSheet {
                showsClose = true
            } else {
                try? await Task.sleep(for: Motion.closeDelay)
                withAnimation(Motion.screen) { showsClose = true }
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                ArtImage("art-star", height: Theme.Size.smallArt)
                    .padding(.top, Theme.Spacing.xxl)
                Text(trialDays == nil ? PaywallConfig.plainHeadline : PaywallConfig.trialHeadline)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let trialDays {
                    TrialTimeline(steps: PaywallConfig.timeline(trialDays: trialDays))
                } else {
                    BenefitList()
                }
                if store.plansFailed {
                    PlansUnavailable { Task { await store.loadPlans() } }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) { actions }
    }

    private var actions: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(priceLine)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .redacted(reason: plan == nil ? .placeholder : [])
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: plan != nil) {
                Task { await buy() }
            }
            TextLinkButton(title: "View all plans") { showsPlans = true }
                .disabled(store.plans.isEmpty)
            PaywallFooter(restore: { Task { await restore() } })
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    @ViewBuilder private var closeButton: some View {
        if showsClose {
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.raised.opacity(0.8), in: .circle)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .padding(.trailing, Theme.Spacing.sm)
            .padding(.top, Theme.Spacing.xs)
            .accessibilityLabel("Close")
            .transition(.opacity)
        }
    }

    private var plan: Plan? {
        store.plans.first { $0.id == selected }
    }

    private var trialDays: Int? {
        if let plan { return plan.trialDays }
        return PaywallConfig.plans.first { $0.id == selected }?.trialDays
    }

    private var ctaTitle: String {
        if let trialDays { return "Start my \(trialDays)-day free trial" }
        return "Continue"
    }

    private var priceLine: String {
        guard let plan else { return "7 days free, then $00.00 per year" }
        if let days = plan.trialDays {
            return "\(days) days free, then \(plan.displayPrice) per \(plan.period) (\(plan.displayPricePerMonth) a month)"
        }
        return "\(plan.displayPrice) per \(plan.period). Cancel anytime."
    }

    private func close() {
        if isSheet {
            dismiss()
        } else {
            model.paywallDismissed = true
        }
    }

    private func buy() async {
        let trial = plan?.trialDays
        // Set before the entitlement flips so the root goes straight to the welcome page, never the app.
        // Only after onboarding: inside the app the sheet simply closes.
        if trial != nil && !isSheet { model.showsTrialStarted = true }
        if let message = await store.purchase(selected) {
            model.showsTrialStarted = false
            notice = Notice(title: "Purchase failed", message: message)
            return
        }
        guard model.entitled else {
            model.showsTrialStarted = false
            return
        }
        purchased = true
        if isSheet { dismiss() }
        if let trial {
            model.trialStart = .now
            // The timeline promises a reminder, so ask for permission if it was never asked.
            _ = await Reminders.requestPermission()
            await Reminders.scheduleTrialEnding(start: .now, trialDays: trial)
        }
    }

    private func restore() async {
        let result = await store.restore()
        if model.entitled {
            if isSheet { dismiss() }
        } else {
            notice = result
        }
    }
}
