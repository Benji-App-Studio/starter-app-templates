import SwiftUI

/// The app's own price page: an envelope with the cards of Premium in it, what was asked for, what it
/// costs, and above the button exactly what will be paid.
struct CustomPaywall: View {
    let feature: PremiumFeature
    let isFirstRun: Bool
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var height: CGFloat = 800
    @State private var isSealed = false

    private var plans: [Plan] {
        PaywallConfig.plans.compactMap { config in store.plans.first { $0.id == config.id } }
    }

    private var plan: Plan? { plans.first { $0.id == selected } ?? plans.first }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                PaywallEnvelope(feature: feature, isSealed: isSealed)
                    // The words and the price always fit; the picture gives way.
                    .frame(width: min(250, max(110, (height - 420) * 0.62)))
                VStack(spacing: Theme.Spacing.xs) {
                    Text(isSealed ? "Premium is open" : feature.title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(isSealed ? "Everything in \(AppConfig.name) is yours now." : feature.message)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
                .animation(Motion.fade, value: isSealed)
                benefits
                if store.plansFailed, plans.isEmpty {
                    failed
                } else if plans.count > 1 {
                    VStack(spacing: Theme.Spacing.xs) {
                        ForEach(plans) { plan in PlanRow(plan: plan, isSelected: plan.id == self.plan?.id) { selected = plan.id } }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollEdgeEffectHidden(true, for: .top)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                IconButton(symbol: "xmark", label: "Close", action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, isFirstRun ? Theme.Spacing.xxs : Theme.Spacing.md)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .paperBackground()
        .noticeAlert($notice)
        .onChange(of: model.entitled) { _, entitled in
            // After the first run the whole page goes into an envelope; here the envelope is sealed.
            guard entitled, !isFirstRun else { return }
            isSealed = true
            Task {
                try? await Task.sleep(for: .seconds(1.5))
                onClose()
            }
        }
    }

    private var benefits: some View {
        VStack(spacing: 0) {
            ForEach(PaywallConfig.benefits) { benefit in
                HStack(spacing: Theme.Spacing.sm) {
                    CategoryDisc(symbol: benefit.symbol, colorIndex: benefit.colorIndex)
                    Text(benefit.title)
                        .font(Theme.Typeface.body)
                        .fontWeight(benefit.feature == feature ? .semibold : .regular)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .frame(minHeight: 52)
                .accessibilityElement(children: .combine)
                if benefit.id != PaywallConfig.benefits.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
            }
        }
        .rowsCard()
    }

    private var failed: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("The price did not load. Check your connection.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            WashButton(title: store.isLoadingPlans ? "Loading" : "Try again", symbol: "arrow.clockwise") {
                Task { await store.loadPlans() }
            }
            .disabled(store.isLoadingPlans)
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(plan?.terms ?? "One payment of $0.00. No subscription.")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .redacted(reason: plan == nil ? .placeholder : [])
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            PrimaryButton(title: buttonTitle, isLoading: store.isWorking, isEnabled: plan != nil && !isSealed) {
                guard let plan else { return }
                Task { notice = await store.purchase(plan.id) }
            }
            HStack(spacing: 0) {
                link("Restore") { Task { notice = await store.restore() } }
                link("Terms") { openURL(AppConfig.termsURL) }
                link("Privacy") { openURL(AppConfig.privacyURL) }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .ground()
    }

    private var buttonTitle: String {
        guard let plan, !plan.isLifetime else { return "Get Premium" }
        return plan.trialDays == nil ? "Subscribe" : "Start the free trial"
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}

/// One plan, for when `PaywallConfig.plans` sells more than the lifetime unlock.
private struct PlanRow: View {
    let plan: Plan
    let isSelected: Bool
    let choose: () -> Void

    var body: some View {
        Button(action: choose) {
            HStack {
                Text(plan.title).font(Theme.Typeface.label)
                Spacer()
                Text(plan.isLifetime ? plan.displayPrice : "\(plan.displayPrice) a \(plan.period)").font(Theme.Typeface.amount)
            }
            .foregroundStyle(Theme.ink)
            .card()
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: 2)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
