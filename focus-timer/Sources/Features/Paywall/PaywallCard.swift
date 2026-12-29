import SwiftUI

/// Deepflow Pro as a card over the room or the shop: four benefits, three plans, CONTINUE, then
/// restore, terms and privacy. Closing always works; nothing in the app waits behind it.
struct PaywallCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(PurchaseStore.self) private var store
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    let onClose: () -> Void
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    /// Counts failed purchases for the error haptic; restore messages share `notice` but not this.
    @State private var failures = 0

    var body: some View {
        CardShell(title: PaywallConfig.title, onClose: onClose) {
            if model.entitled {
                PetView(skin: room.skin, pose: .happy, size: Theme.Size.pose * 0.6)
                Text("YOU HAVE PRO. THANK YOU FOR BAKING WITH US!")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Button("YAY!", action: onClose)
                    .buttonStyle(.compact(.cream))
            } else {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { BenefitRow(benefit: $0) }
                }
                Text(PaywallConfig.choosePlan)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, Theme.Spacing.xs)
                plans
                Button(store.isWorking ? "ONE MOMENT..." : "CONTINUE", action: purchase)
                    .buttonStyle(.compact(.coral))
                    .disabled(store.isWorking || store.plans.isEmpty)
                links
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
            }
        }
        .noticeAlert($notice)
        .animation(Motion.step, value: model.entitled)
        .animation(Motion.quick, value: store.isWorking)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.error, trigger: failures)
        .task { if store.plans.isEmpty { await store.loadPlans() } }
    }

    @ViewBuilder
    private var plans: some View {
        if store.plansFailed && !store.isLoadingPlans {
            VStack(spacing: Theme.Spacing.xs) {
                Text("THE PLANS DIDN'T LOAD.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                Button("TRY AGAIN") { Task { await store.loadPlans() } }
                    .buttonStyle(.compact(.cream, height: Theme.Size.smallButton))
            }
        } else {
            let shown = store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder) : store.plans
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(shown) { plan in
                    PlanTile(plan: plan, saving: saving(for: plan, among: shown), selected: plan.id == selected) {
                        selected = plan.id
                    }
                }
            }
            .padding(.top, Theme.Spacing.xs)
            .redacted(reason: store.plans.isEmpty ? .placeholder : [])
        }
    }

    private var links: some View {
        HStack(spacing: Theme.Spacing.xs) {
            link("RESTORE") { Task { notice = await store.restore() } }
            link("TERMS") { openURL(AppConfig.termsURL) }
            link("PRIVACY") { openURL(AppConfig.privacyURL) }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("(\(title))")
                .font(Theme.Typeface.caption)
                .underline()
                .foregroundStyle(Theme.inkSoft)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Typeface.fit)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
        }
        .buttonStyle(PressStyle())
    }

    /// The yearly plan's saving against twelve months of the monthly one.
    private func saving(for plan: Plan, among plans: [Plan]) -> Int? {
        guard plan.id == .yearly, let monthly = plans.first(where: { $0.id == .monthly }), monthly.price > 0 else { return nil }
        let full = monthly.price * 12
        let ratio = NSDecimalNumber(decimal: (full - plan.price) / full).doubleValue
        let percent = Int((ratio * 100).rounded())
        return percent > 0 ? percent : nil
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
                failures += 1
            }
        }
    }
}
