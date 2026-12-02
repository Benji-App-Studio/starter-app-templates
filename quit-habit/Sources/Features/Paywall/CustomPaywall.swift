import SwiftUI

/// The counter is ready; the paywall shows the first four markers dated from today, what the app
/// does, and the two plans. The primary button sits where onboarding's did.
struct CustomPaywall: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var startDate = Date.now

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }

    private var subheadline: String {
        let profile = model.profile
        return PaywallConfig.subheadline
            .replacing("{money}", with: profile.currency.format(profile.costPerDay))
            .replacing("{units}", with: profile.habit.habit.units(Double(profile.unitsPerDay)))
    }

    private var ctaTitle: String {
        guard let plan = selectedPlan else { return "Continue" }
        if let days = plan.trialDays { return "Start my \(days)-day free trial" }
        return PaywallConfig.cta
            .replacing("{price}", with: plan.displayPrice)
            .replacing("{period}", with: plan.period)
    }

    /// The trial line when the plan has one, then the footnote.
    private var note: String {
        guard let plan = selectedPlan, let days = plan.trialDays else { return PaywallConfig.footnote }
        return "\(days) days free, then \(plan.displayPrice) a \(plan.period). \(PaywallConfig.footnote)"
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
        let first = MilestoneProgress(startedAt: startDate, now: startDate)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.trailTitle)
                        .font(Theme.Typeface.labelStrong)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    MilestoneTrail(
                        milestones: Array(Milestone.all.prefix(PaywallConfig.trailMarkers)),
                        progress: first,
                        startedAt: startDate,
                        now: startDate,
                        labels: .planned
                    )
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        DetailRow(symbol: benefit.symbol, title: benefit.text, detail: benefit.detail)
                    }
                }

                VStack(spacing: Theme.Spacing.xs) {
                    if store.plans.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.optionRow * 2)
                    }
                    ForEach(store.plans) { plan in
                        PlanRow(
                            plan: plan,
                            savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                            isSelected: plan.id == selected
                        ) {
                            selected = plan.id
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionDock(note: note, title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase) {
                PaywallLinks(isDisabled: store.isWorking, onRestore: restore)
            }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
