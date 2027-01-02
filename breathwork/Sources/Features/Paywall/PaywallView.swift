import SwiftUI

/// The hard paywall: it has no way past it but a plan or a restore. The instrument on it carries the paper
/// of the breath that was made ready in the first run.
struct PaywallView: View {
    @Environment(Profile.self) private var profile
    @Environment(PurchaseStore.self) private var store
    @Environment(InstrumentStage.self) private var stage
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var choice = PaywallConfig.defaultPlan
    @State private var notice: Notice?

    var body: some View {
        if store.showsDashboardPaywall { DashboardPaywall() } else { page }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                PaperedConcertina(level: PaperedConcertina.rest, paper: paper)
                    .instrumentSpot(.paywall)
                    .frame(height: typeSize.isAccessibilitySize ? 120 : 168)
                    .frame(maxWidth: .infinity)
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                plans
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(PaywallConfig.features) { FeatureRow(feature: $0) }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .background(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .noticeAlert($notice)
        .onAppear {
            stage.level = PaperedConcertina.rest
            stage.paper = paper
        }
        // Each time: after a free trial the page must not offer another one.
        .task { if !store.isLoadingPlans { await store.loadPlans() } }
    }

    private var paper: BellowsPaper { profile.dailyExercise.category.paper }

    // MARK: Plans

    @ViewBuilder
    private var plans: some View {
        if store.plans.isEmpty && store.plansFailed {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("The App Store does not answer.").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                Button("Try again") { Task { await store.loadPlans() } }
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tap)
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
                link("Restore") { Task { notice = await store.restore() } }
                    .disabled(store.isWorking)
                link("Terms") { openURL(AppConfig.termsURL) }
                link("Privacy") { openURL(AppConfig.privacyURL) }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.page)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap)
            .contentShape(.rect)
    }

    private var button: String { chosen?.trialDays.map { "Try \($0) days free" } ?? "Subscribe" }

    private var terms: String {
        guard let chosen else { return " " }
        let price = "\(chosen.displayPrice) a \(chosen.period)"
        if let days = chosen.trialDays { return "\(days) days free, then \(price). Cancel any time in the App Store." }
        return "\(price), until you cancel in the App Store."
    }

    private func buy() {
        guard let chosen else { return }
        Task { notice = await store.purchase(chosen.id) }
    }
}
