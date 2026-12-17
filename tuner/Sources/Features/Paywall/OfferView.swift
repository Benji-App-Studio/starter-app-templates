import SwiftUI

/// "Choose your plan": a photo with the X, what Pro unlocks, the free-trial switch, what is due
/// today, the two plans and the purchase button. The last paywall page and the plans sheet.
struct OfferView: View {
    /// The X: closes without buying.
    let onClose: () -> Void
    /// After "You're all set".
    let onDone: () -> Void

    @Environment(PurchaseStore.self) private var store
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsSuccess = false
    /// The switch mirrors the selection: on picks the trial plan, off the other one.
    @State private var trialSwitchOn = true

    private var plans: [Plan] {
        store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder(for:)) : store.plans
    }

    private var selectedPlan: Plan? { plans.first { $0.id == selected } }
    private var trialPlan: Plan? { plans.first(where: \.hasTrial) }
    private var otherPlan: Plan? { plans.first { !$0.hasTrial } }
    private var trialOn: Bool { selectedPlan?.hasTrial == true }

    private func trialSwitchChanged(_ on: Bool) {
        guard on != trialOn else { return }
        selected = on ? (trialPlan?.id ?? selected) : (otherPlan?.id ?? selected)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // The photo runs under the status bar and fades into the page, the title on its
                // lower edge, like the reference.
                Image("Hero")
                    .resizable()
                    .scaledToFill()
                    .frame(height: Theme.Size.courseArt * 1.5)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .overlay {
                        LinearGradient(colors: [Theme.background.opacity(0.35), .clear, Theme.background],
                                       startPoint: .top, endPoint: .bottom)
                    }
                    .padding(.horizontal, -Theme.Spacing.gutter)
                    .padding(.bottom, -Theme.Spacing.section * 2)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.offerTitle)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.offerSubtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        Label {
                            Text(benefit.text)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                }
                if trialPlan != nil {
                    trialSwitch
                    dueToday
                }
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(plans) { plan in
                        PlanRow(plan: plan, isSelected: selected == plan.id) { selected = plan.id }
                            .redacted(reason: store.plans.isEmpty ? .placeholder : [])
                    }
                    if store.plansFailed {
                        LinkButton(title: "Couldn't load plans. Try again", color: Theme.accent) {
                            Task { await store.loadPlans() }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(.container, edges: .top)
        .topScrim()
        .overlay(alignment: .topLeading) {
            CloseButton(action: onClose)
                .background(Theme.background.opacity(0.6), in: .circle)
                .padding(.horizontal, Theme.Spacing.gutter)
                .accessibilityIdentifier("paywall-close")
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .onChange(of: trialSwitchOn) { _, on in trialSwitchChanged(on) }
        .onChange(of: selected) { trialSwitchOn = trialOn }
        .alert("You're all set", isPresented: $showsSuccess) {
            Button("OK", action: onDone)
        } message: {
            Text("Your purchase was successful. Every tuning, course and chord game is unlocked.")
        }
    }

    private var trialSwitch: some View {
        Toggle(isOn: $trialSwitchOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(trialOn ? PaywallConfig.trialOnTitle : PaywallConfig.trialOffTitle)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(PaywallConfig.trialDetail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .tint(Theme.success)
        .card(padding: Theme.Spacing.md)
        .accessibilityIdentifier("paywall-trial")
    }

    private var dueToday: some View {
        HStack {
            Text("Due today")
                .font(Theme.Typeface.callout.weight(.semibold))
            Spacer()
            if trialOn, let plan = selectedPlan {
                Text("\(plan.trialDays) days free")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.success)
                Text(zeroPrice)
                    .font(Theme.Typeface.callout.weight(.bold))
            } else {
                Text(selectedPlan?.displayPrice ?? "")
                    .font(Theme.Typeface.callout.weight(.bold))
            }
        }
        .foregroundStyle(Theme.ink)
        .monospacedDigit()
        .padding(.horizontal, Theme.Spacing.xxs)
    }

    private var zeroPrice: String {
        Decimal(0).formatted(.currency(code: selectedPlan?.currencyCode ?? "USD"))
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: trialOn ? "Try for \(zeroPrice)" : "Continue",
                          isLoading: store.isPurchasing, isEnabled: !store.plans.isEmpty) {
                purchase()
            }
            .accessibilityIdentifier("paywall-purchase")
            Text(selectedPlan.map { trialOn ? "\($0.billingLine). \(PaywallConfig.footnote)" : PaywallConfig.footnote } ?? "")
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
            PaywallLinks(notice: $notice)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .background(Theme.background)
    }

    private func purchase() {
        guard let plan = selectedPlan else { return }
        Task {
            if let error = await store.purchase(plan.id) {
                notice = Notice(title: "Purchase failed", message: error)
                return
            }
            guard store.isEntitledNow else { return }
            if plan.hasTrial, await Reminders.currentPermission() == .granted {
                await Reminders.scheduleTrialEnding(trialDays: plan.trialDays)
            }
            showsSuccess = true
        }
    }
}
