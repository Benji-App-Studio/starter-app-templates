import SwiftUI

/// The plans. The top says what was tapped; the three rows say what Pro has; the line under the
/// button says what is paid and when.
struct PaywallView: View {
    let reason: PaywallReason
    let isSheet: Bool
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var choice = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
                .onChange(of: model.entitled) { _, entitled in if entitled { onClose() } }
        } else {
            page
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // At the largest text the words need the room.
                if !typeSize.isAccessibilitySize { RepeatingLines() }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(reason.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(reason.text)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)
                plans
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.features) { feature in FeatureRow(feature: feature) }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer()
                SheetCloseButton(action: onClose)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.top, isSheet ? Theme.Spacing.sm : 0)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .background(Theme.background)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .noticeAlert($notice)
        // Each time: after a free trial the page must not offer another one.
        .task { if !store.isLoadingPlans { await store.loadPlans() } }
        .onChange(of: model.entitled) { _, entitled in if entitled, isSheet { onClose() } }
    }

    // MARK: Plans

    @ViewBuilder
    private var plans: some View {
        if store.plans.isEmpty && store.plansFailed {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("The App Store does not answer.").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Button("Try again") { Task { await store.loadPlans() } }
                    .font(Theme.Typeface.headline)
                    .frame(minHeight: Theme.Size.target)
            }
            .card()
        } else {
            let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
                                              : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
            layout {
                ForEach(store.plans.isEmpty ? PaywallConfig.plans.map(Plan.placeholder) : store.plans) { plan in
                    PlanTile(plan: plan, isSelected: (chosen?.id ?? choice) == plan.id) { choice = plan.id }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .redacted(reason: store.plans.isEmpty ? .placeholder : [])
            .disabled(store.plans.isEmpty)
            .sensoryFeedback(.selection, trigger: choice)
        }
    }

    private var chosen: Plan? { store.plans.first { $0.id == choice } ?? store.plans.first }

    private var bottom: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(terms)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: button, isWorking: store.isWorking, action: buy)
                .disabled(chosen == nil || store.isWorking)
            HStack(spacing: Theme.Spacing.lg) {
                link("Restore", action: restore)
                link("Terms") { openURL(AppConfig.termsURL) }
                link("Privacy") { openURL(AppConfig.privacyURL) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
            .contentShape(.rect)
    }

    private var button: String {
        guard let chosen else { return "Get Pro" }
        if let days = chosen.trialDays { return "Try \(days) days free" }
        return chosen.id == .lifetime ? "Buy once" : "Get Pro"
    }

    private var terms: String {
        guard let chosen else { return " " }
        let price = "\(chosen.displayPrice) \(chosen.periodLabel)"
        if let days = chosen.trialDays {
            return "\(days) days free, then \(price). Cancel any time in the App Store."
        }
        return chosen.id == .lifetime ? "\(chosen.displayPrice), paid one time. It never renews." : "\(price), until you cancel."
    }

    private func restore() {
        Task {
            let result = await store.restore()
            // With Pro this page closes, and an alert on it would go with it.
            if model.entitled { model.say("Pro is open again") } else { notice = result }
        }
    }

    private func buy() {
        guard let chosen else { return }
        model.purchased = chosen
        // Only the plans after the first run lead to the welcome page.
        model.showsProWelcome = !isSheet
        Task {
            notice = await store.purchase(chosen.id)
            if !model.entitled { model.showsProWelcome = false }
        }
    }
}
