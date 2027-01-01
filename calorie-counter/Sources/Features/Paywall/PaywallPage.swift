import SwiftUI

/// The price page: what Premium opens, every plan with its full price, and a clear way past it. The same
/// page stands at the end of the quiz and behind every lock in the app.
struct PaywallPage: View {
    let lock: PremiumLock?
    let closeTitle: String
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var picked = PlanID.yearly
    @State private var notice: Notice?

    /// The welcome price takes the place of the yearly one for people who have seen it.
    private var plans: [Plan] {
        let hidden: PlanID = model.hasWelcomePrice && store.plan(.offer) != nil ? .yearly : .offer
        return store.plans.filter { $0.id != hidden }.sorted { order($0.id) < order($1.id) }
    }

    private var chosen: Plan? { plans.first { $0.id == picked } ?? plans.first }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                QuizTitle(title: lock?.title ?? PaywallConfig.title, detail: PaywallConfig.detail)
                VStack(spacing: Theme.Spacing.xs) {
                    if store.plansFailed {
                        failure
                    } else if plans.isEmpty {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: Theme.Radius.tile, style: .continuous).fill(Theme.card).frame(height: 66)
                        }
                        .accessibilityHidden(true)
                    } else {
                        ForEach(plans) { plan in
                            PlanRow(plan: plan, monthly: store.plan(.monthly), isPicked: plan.id == chosen?.id) { picked = plan.id }
                        }
                    }
                }
                benefits
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .footBar {
            if let chosen {
                Text(chosen.terms)
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(buyTitle, action: buy)
                .buttonStyle(.primary)
                .disabled(chosen == nil || store.isWorking)
            HStack {
                Button(closeTitle, action: onClose)
                Spacer()
                Button(store.isRestoring ? "Restoring…" : "Restore") { Task { notice = await store.restore() } }
            }
            .font(Theme.Typeface.calloutStrong)
            .foregroundStyle(Theme.ink)
            .buttonStyle(PaywallLinkStyle())
            .disabled(store.isWorking)
        }
        .sensoryFeedback(.selection, trigger: picked)
        .noticeAlert($notice)
    }

    private var buyTitle: String {
        if store.isPurchasing { return "One moment…" }
        guard let chosen else { return "Get Premium" }
        return chosen.trialDays > 0 ? "Start \(chosen.trialDays.counted("free day"))" : "Get Premium"
    }

    private var failure: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("The prices did not load. Check your connection.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
                .multilineTextAlignment(.center)
            Button(store.isLoadingPlans ? "Loading…" : "Try again") { Task { await store.loadPlans() } }
                .buttonStyle(.chip)
                .disabled(store.isLoadingPlans)
        }
        .frame(maxWidth: .infinity)
        .card()
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(PaywallConfig.benefits, id: \.title) { benefit in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .font(Theme.Typeface.strong)
                        .foregroundStyle(Theme.accent)
                        .frame(width: 28)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(benefit.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text(benefit.detail).font(Theme.Typeface.callout).foregroundStyle(Theme.body)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            LegalLine().frame(maxWidth: .infinity)
        }
        .card()
    }

    private func order(_ id: PlanID) -> Int {
        switch id {
        case .offer, .yearly: 0
        case .monthly: 1
        case .family: 2
        }
    }

    private func buy() {
        guard let chosen else { return }
        Task { notice = await store.purchase(chosen.id) }
    }
}

private struct PaywallLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}
