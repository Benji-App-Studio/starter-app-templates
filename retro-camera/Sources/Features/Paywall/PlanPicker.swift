import SwiftUI

/// The plans step: a before and after, what Pro adds, the plans and a free-trial switch that picks
/// the plan with the trial.
struct PlanPicker: View {
    @Binding var selected: PlanID
    let trialDays: Int

    @Environment(PurchaseStore.self) private var store

    /// The switch mirrors the selection: on means the plan with the trial.
    @State private var trialOn = true

    private func hasTrial(_ id: PlanID) -> Bool {
        store.plans.first { $0.id == id }?.trialDays != nil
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
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            BeforeAfter(sample: "sample-rooftop", before: EditRecipe(presetID: "original", crop: .sixteenNine),
                        after: EditRecipe(presetID: "nightbus800", light: .flare, crop: .sixteenNine), showsAfter: true)
                .frame(height: 200)
                .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(PaywallConfig.subheadline)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.benefits) { benefit in
                    Label {
                        Text(benefit.text).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                    }
                    .font(Theme.Typeface.body)
                }
            }

            VStack(spacing: Theme.Spacing.sm) {
                if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                    PlansUnavailable { Task { await store.loadPlans() } }
                } else if store.plans.isEmpty {
                    ForEach(PaywallConfig.plans, id: \.id) { config in
                        PlanRow(plan: .placeholder(for: config), savingsPercent: nil, isSelected: config.id == selected) {}
                            .redacted(reason: .placeholder)
                            .disabled(true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Loading plans")
                } else {
                    ForEach(store.plans) { plan in
                        PlanRow(plan: plan, savingsPercent: plan.id == .yearly ? savingsPercent : nil,
                                isSelected: plan.id == selected) { selected = plan.id }
                    }
                    if store.plans.contains(where: { $0.trialDays != nil }) {
                        Toggle(isOn: $trialOn) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Free trial").font(Theme.Typeface.headline)
                                Text("\(trialDays) days free, then billed weekly")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.secondary)
                            }
                        }
                        .tint(Theme.accent)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                }
            }
            .animation(Motion.step, value: store.plans.isEmpty)
        }
        .onAppear { trialOn = hasTrial(selected) }
        .onChange(of: selected) { _, id in trialOn = hasTrial(id) }
        .onChange(of: store.plans) { trialOn = hasTrial(selected) }
        .onChange(of: trialOn) { _, on in
            guard hasTrial(selected) != on,
                  let plan = store.plans.first(where: { ($0.trialDays != nil) == on }) else { return }
            selected = plan.id
        }
    }
}

struct PlanRow: View {
    let plan: Plan
    let savingsPercent: Int?
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            Group {
                if typeSize.isAccessibilitySize {
                    // Stacked, so each line gets the full width at the largest text sizes.
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            mark
                            Text(plan.title).font(Theme.Typeface.headline)
                        }
                        if let savingsPercent { savings(savingsPercent) }
                        subtitleText
                        price
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    HStack(spacing: Theme.Spacing.sm) {
                        mark
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            HStack(spacing: Theme.Spacing.xs) {
                                Text(plan.title).font(Theme.Typeface.headline)
                                if let savingsPercent { savings(savingsPercent) }
                            }
                            subtitleText
                        }
                        Spacer(minLength: Theme.Spacing.sm)
                        price
                    }
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.accent : Theme.hairline, lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var mark: some View {
        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
            .contentTransition(.symbolEffect(.replace))
    }

    private func savings(_ percent: Int) -> some View {
        Text("Save \(percent)%")
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.accent)
    }

    private var subtitleText: some View {
        Text(subtitle)
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
    }

    private var price: some View {
        Text("\(plan.displayPrice) / \(plan.period)")
            .font(Theme.Typeface.callout.weight(.semibold))
            .monospacedDigit()
    }

    private var subtitle: String {
        if let days = plan.trialDays { return "\(days) days free, then billed weekly" }
        return plan.id == .yearly ? "\(plan.displayPricePerWeek) a week, billed yearly" : "Billed weekly"
    }
}
