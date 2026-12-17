import SwiftUI

/// The plans step's price block, like the reference: the price of the chosen plan, centred, and one
/// bordered row with a native switch. On means the weekly plan with its free trial; off means the
/// yearly plan. Without a trial plan the two plans are a segmented picker.
struct PlanPicker: View {
    @Binding var selected: PlanID
    let trialDays: Int

    @Environment(PurchaseStore.self) private var store

    private var plan: Plan? { store.plans.first { $0.id == selected } }
    private var trialPlan: Plan? { store.plans.first { $0.trialDays != nil } }
    private var otherPlan: Plan? { store.plans.first { $0.trialDays == nil } }

    /// Mirrors the selection: on means the plan with the trial.
    @State private var trialOn = true

    private var savingsPercent: Int? {
        guard let weekly = store.plans.first(where: { $0.id == .weekly }),
              let yearly = store.plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                PlansUnavailable { Task { await store.loadPlans() } }
            } else if let plan {
                priceBlock(plan)
                if trialPlan != nil && otherPlan != nil {
                    trialRow
                } else if trialPlan == nil && store.plans.count > 1 {
                    Picker("Plan", selection: $selected) {
                        ForEach(store.plans) { Text($0.title).tag($0.id) }
                    }
                    .pickerStyle(.segmented)
                }
            } else {
                priceBlock(.placeholder(for: PaywallConfig.plans[0]))
                    .redacted(reason: .placeholder)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Loading plans")
            }
        }
        .animation(Motion.step, value: selected)
        .animation(Motion.step, value: store.plans.isEmpty)
        .onAppear { trialOn = plan?.trialDays != nil }
        .onChange(of: selected) { trialOn = plan?.trialDays != nil }
        .onChange(of: store.plans) { trialOn = plan?.trialDays != nil }
        .onChange(of: trialOn) { _, on in
            guard (plan?.trialDays != nil) != on, let next = on ? trialPlan : otherPlan else { return }
            selected = next.id
        }
    }

    private func priceBlock(_ plan: Plan) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(lead(plan))
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            Text("\(plan.displayPrice) a \(plan.period)")
                .font(.system(.title2, design: .serif, weight: .bold))
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(fine(plan))
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var trialRow: some View {
        Toggle(isOn: $trialOn) {
            Text("\(trialDays)-day free trial")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
        }
        .tint(Theme.ink)
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 56)
        .overlay(Rectangle().strokeBorder(Theme.ink.opacity(0.85), lineWidth: 1))
    }

    private func lead(_ plan: Plan) -> String {
        if let days = plan.trialDays { return "\(days) days free, then" }
        if plan.id == .yearly, let savingsPercent { return "Save \(savingsPercent)% against weekly" }
        return "Billed every \(plan.period)"
    }

    private func fine(_ plan: Plan) -> String {
        if plan.id == .yearly { return "\(plan.displayPricePerWeek) a week, billed yearly. Cancel anytime." }
        return "Renews automatically. Cancel anytime."
    }
}
