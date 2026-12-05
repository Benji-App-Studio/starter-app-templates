import SwiftUI

/// The plans page, as in the reference: Before and After pictures, "Choose your plan" over a
/// two-by-two grid with a per-day price, what's included, then Continue with Restore, Terms and
/// Privacy under it. The X closes it (soft paywall). A purchase ends on "You're all set".
struct PlansView: View {
    let onClose: () -> Void
    var onPurchased: () -> Void = {}

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selection: PlanID = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var showsSuccess = false

    private var columns: [GridItem] {
        let count = typeSize.isAccessibilitySize ? 1 : 2
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: count)
    }

    private var selectedPlan: Plan? { store.plan(selection) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                BeforeAfterArt()
                VStack(spacing: Theme.Spacing.xs) {
                    Text(PaywallConfig.headline.replacing("{name}", with: model.dog.name))
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                .multilineTextAlignment(.center)
                planGrid
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(PaywallConfig.benefits) { benefit in
                        Label {
                            Text(benefit.text).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                        }
                    }
                }
                .card(padding: Theme.Spacing.lg)
                Text(PaywallConfig.footnote)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                CloseButton(action: onClose)
                Spacer()
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .background(Theme.background.ignoresSafeArea(edges: .top))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                if let selectedPlan {
                    Text(selectedPlan.billingLine)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.opacity)
                }
                PrimaryButton(title: selectedPlan?.hasTrial == true ? "Start free trial" : "Continue",
                              isLoading: store.isPurchasing, isEnabled: selectedPlan != nil && !store.isRestoring, action: buy)
                PaywallLinks(notice: $notice)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .animation(Motion.quick, value: selection)
        }
        .background(Theme.background.ignoresSafeArea())
        .noticeAlert($notice)
        .alert("You're all set", isPresented: $showsSuccess) {
            Button("OK", action: onPurchased)
        } message: {
            Text("Your purchase was successful. Every lesson is open.")
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    @ViewBuilder private var planGrid: some View {
        if store.plansFailed && store.plans.isEmpty {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Plans couldn't load. Check your connection.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                LinkButton(title: "Try again", color: Theme.accent) { Task { await store.loadPlans() } }
            }
            .card()
        } else {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(PaywallConfig.plans, id: \.id) { config in
                    let plan = store.plan(config.id) ?? Plan.placeholder(for: config)
                    PlanTile(plan: plan, isSelected: selection == config.id) { selection = config.id }
                        .redacted(reason: store.plan(config.id) == nil ? .placeholder : [])
                        .disabled(store.plan(config.id) == nil)
                }
            }
        }
    }

    private func buy() {
        Task {
            if let error = await store.purchase(selection) {
                notice = Notice(title: "Purchase failed", message: error)
            } else if model.entitled {
                showsSuccess = true
            }
        }
    }
}
