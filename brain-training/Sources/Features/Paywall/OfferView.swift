import SwiftUI

/// The offer: what Pro unlocks, the weekly plan with its free trial picked, other plans one tap
/// away, and the purchase button with honest billing words. Used as the last paywall page and as
/// the plans sheet inside the app.
struct OfferView: View {
    /// The X: closes without buying.
    let onClose: () -> Void
    /// After "You're all set".
    let onDone: () -> Void

    @Environment(PurchaseStore.self) private var store
    @State private var selected: PlanID = PaywallConfig.defaultPlan
    @State private var showsAllPlans = false
    @State private var notice: Notice?
    @State private var showsSuccess = false
    @ScaledMetric(relativeTo: .callout) private var iconWidth: CGFloat = 26
    @Environment(\.dynamicTypeSize) private var typeSize

    private var plans: [Plan] {
        store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder(for:)) : store.plans
    }

    private var visiblePlans: [Plan] {
        showsAllPlans ? plans : plans.filter { $0.id == PaywallConfig.defaultPlan || $0.id == selected }
    }

    private var selectedPlan: Plan? { plans.first { $0.id == selected } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HStack {
                    Spacer()
                    CloseButton(action: onClose)
                        .accessibilityIdentifier("paywall-close")
                }
                HStack(alignment: .center, spacing: Theme.Spacing.md) {
                    Text("\(PaywallConfig.offerLead)\(Text(PaywallConfig.offerAccent).foregroundStyle(Theme.accent))\(PaywallConfig.offerTail)")
                        .font(Theme.Typeface.title.weight(.heavy))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    // At accessibility sizes the headline needs the whole width.
                    if !typeSize.isAccessibilitySize {
                        Mascot(pose: .trophy, size: Theme.Size.smallArt)
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits, id: \.text) { benefit in
                        Label {
                            Text(benefit.text)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol)
                                .foregroundStyle(Theme.accent)
                                .frame(width: iconWidth)
                        }
                    }
                }
                VStack(spacing: Theme.Spacing.lg) {
                    ForEach(visiblePlans) { plan in
                        PlanRow(plan: plan, isSelected: selected == plan.id, savings: savings(for: plan)) {
                            selected = plan.id
                        }
                        .redacted(reason: store.plans.isEmpty ? .placeholder : [])
                    }
                    if !showsAllPlans, plans.count > 1 {
                        LinkButton(title: "See all plans", color: Theme.accent) { showsAllPlans = true }
                            .accessibilityIdentifier("paywall-all-plans")
                    }
                    if store.plansFailed {
                        LinkButton(title: "Couldn't load plans. Try again", color: Theme.accent) {
                            Task { await store.loadPlans() }
                        }
                    }
                }
                .motion(Motion.quick, value: showsAllPlans)
                security
                if typeSize.isAccessibilitySize {
                    legal
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .pageBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                if let selectedPlan {
                    Text(selectedPlan.hasTrial ? "No payment now. \(selectedPlan.billingLine)." : selectedPlan.billingLine)
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                PrimaryButton(title: selectedPlan?.hasTrial == true ? "Start free trial" : "Continue",
                              isLoading: store.isPurchasing, isEnabled: !store.plans.isEmpty) {
                    purchase()
                }
                .accessibilityIdentifier("paywall-purchase")
                if !typeSize.isAccessibilitySize {
                    legal
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .bottomBarBackground()
        }
        .noticeAlert($notice)
        .alert("You're all set", isPresented: $showsSuccess) {
            Button("Start training", action: onDone)
        } message: {
            Text("Every game and self-check is unlocked. Enjoy Brightwit Pro.")
        }
    }

    /// The renewal footnote and Restore, Terms and Privacy. Pinned under the button normally; at
    /// accessibility sizes it moves into the scroll so the pinned bar stays short.
    private var legal: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            PaywallLinks(notice: $notice)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .frame(maxWidth: .infinity)
    }

    /// "Secured with the App Store": the reassurance card under the plans, as in the reference.
    private var security: some View {
        Label {
            Text(PaywallConfig.security)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "checkmark.shield.fill")
                .foregroundStyle(Theme.success)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(Theme.surface.opacity(0.6), in: .rect(cornerRadius: Theme.Radius.row))
    }

    /// Yearly against paying weekly for a year, rounded down, so the claim is never larger than
    /// the real saving.
    private func savings(for plan: Plan) -> String? {
        guard plan.days == 365, let weekly = plans.first(where: { $0.days == 7 }), weekly.price > 0 else { return nil }
        let yearOfWeeks = weekly.price * 52
        guard yearOfWeeks > plan.price else { return nil }
        // intValue overflows on a full-precision Decimal quotient and reads 0, so go through Double.
        let percent = Int(NSDecimalNumber(decimal: (yearOfWeeks - plan.price) / yearOfWeeks * 100).doubleValue)
        return percent > 0 ? "Save \(percent)% against weekly" : nil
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
