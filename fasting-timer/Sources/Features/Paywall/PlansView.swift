import SwiftUI

/// The plans page: goal headline, three plan cards with per-week prices and computed savings,
/// what's included, sample reviews, then Continue to the "You have chosen" sheet. The X closes it.
struct PlansView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var selection: PlanID = PaywallConfig.defaultPlan
    @State private var confirming: Plan?
    @State private var notice: Notice?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var profile: Profile { model.profile }
    private var codeApplied: Bool { model.redeemedCode != nil }

    /// With an invite code, the 12-month card carries the offer price.
    private var shownIDs: [PlanID] {
        PaywallConfig.plans.map { codeApplied && $0.id == .twelveMonths ? .offer : $0.id }
    }

    private var headline: String {
        PaywallConfig.headline
            .replacing("{target}", with: Units.weight(profile.targetKg, metric: profile.usesMetric))
            .replacing("{date}", with: BodyMath.goalDate(from: profile.startWeightKg, to: profile.targetKg).formatted(.dateTime.month(.wide).day()))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.sm) {
                    ProBadge()
                    Text(headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                planList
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
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(ShowcaseConfig.paywallReviews, id: \.name) { review in
                        ReviewCard(name: review.name, text: review.text)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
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
                PrimaryButton(title: "Continue", isEnabled: store.plan(selection) != nil) {
                    confirming = store.plan(selection)
                }
                Text("Cancel anytime")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                PaywallLinks(notice: $notice)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .background(Theme.background)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .background(Theme.background.ignoresSafeArea())
        .sheet(item: $confirming) { plan in
            PlanConfirmSheet(plan: plan)
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selection)
        .onAppear {
            if codeApplied { selection = .offer }
        }
    }

    @ViewBuilder private var planList: some View {
        if store.plansFailed && store.plans.isEmpty {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Plans couldn't load. Check your connection.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                LinkButton(title: "Try again", color: Theme.accent) { Task { await store.loadPlans() } }
            }
            .card()
        } else if !typeSize.isAccessibilitySize && typeSize <= .xLarge {
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                ForEach(shownIDs, id: \.self) { id in
                    let plan = store.plan(id) ?? Plan.placeholder(for: PaywallConfig.plans.first { $0.id == id } ?? PaywallConfig.offer)
                    PlanColumn(plan: plan, savings: plan.percentOff(comparedTo: store.plan(.oneMonth)),
                               isSelected: selection == id) { selection = id }
                        .redacted(reason: store.plan(id) == nil ? .placeholder : [])
                        .disabled(store.plan(id) == nil)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(shownIDs, id: \.self) { id in
                    let plan = store.plan(id) ?? Plan.placeholder(for: PaywallConfig.plans.first { $0.id == id } ?? PaywallConfig.offer)
                    PlanCard(plan: plan, savings: plan.percentOff(comparedTo: store.plan(.oneMonth)),
                             isSelected: selection == id) { selection = id }
                        .redacted(reason: store.plan(id) == nil ? .placeholder : [])
                        .disabled(store.plan(id) == nil)
                }
            }
        }
    }
}
