import SwiftUI

/// The soft paywall after the quiz. "Not now" leads to the discount wheel; Back returns to the plan.
/// Inside the app it opens as a sheet over locked features, and both close it instead.
struct PaywallView: View {
    var onClose: (() -> Void)?
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var selection = PaywallConfig.defaultPlan
    @State private var showsAllPlans = false
    @State private var notice: Notice?

    private var mainPlans: [Plan] {
        if store.plans.isEmpty {
            return PaywallConfig.plans.filter(\.onMainPaywall).map(Plan.placeholder)
        }
        return store.plans.filter { PaywallConfig.config($0.id)?.onMainPaywall == true }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.lead)
                        .foregroundStyle(Theme.ink)
                    Text(PaywallConfig.headlineSerif)
                        .font(Theme.Typeface.hero)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, Theme.Spacing.xxl)
                .padding(.horizontal, Theme.Spacing.gutter)
                LandscapeScene()
                    .frame(height: 220)
                VStack(spacing: Theme.Spacing.sm) {
                    if store.plansFailed && store.plans.isEmpty {
                        plansUnavailable
                    } else {
                        ForEach(mainPlans) { plan in
                            PlanCard(plan: plan, config: PaywallConfig.config(plan.id), isSelected: selection == plan.id,
                                     isLoading: store.plans.isEmpty) {
                                selection = plan.id
                            }
                            .disabled(store.plans.isEmpty)
                        }
                    }
                    Button("View all plans") { showsAllPlans = true }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .underline()
                        .foregroundStyle(Theme.ink)
                        .frame(minHeight: Theme.Size.target)
                        .disabled(store.plans.isEmpty)
                    PaywallLinks(notice: $notice)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.lg)
                .background(Theme.paper)
            }
        }
        .background(alignment: .top) { Theme.skyTint.frame(height: 420).ignoresSafeArea() }
        .background(Theme.paper.ignoresSafeArea())
        .overlay(alignment: .topTrailing) {
            Button { if let onClose { onClose() } else { model.funnel = .wheel } } label: {
                Text(onClose == nil ? "Not now" : "Close")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .padding(.horizontal, Theme.Spacing.sm)
                    .frame(minWidth: Theme.Size.target, minHeight: 36)
                    .background(.ultraThinMaterial, in: .capsule)
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .foregroundStyle(Theme.muted)
            .padding(.trailing, Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomActionBar(title: store.isWorking ? "Purchasing…" : "Continue", isEnabled: !store.isWorking && !store.plans.isEmpty,
                            onBack: back, onPrimary: purchase)
                .background(Theme.paper)
        }
        .sheet(isPresented: $showsAllPlans) {
            AllPlansSheet(selection: $selection, notice: $notice, onContinue: purchase)
        }
        .noticeAlert($notice)
        .task { if store.plans.isEmpty { await store.loadPlans() } }
    }

    private var plansUnavailable: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("Plans couldn't load. Check your connection.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.body)
            Button("Try again") { Task { await store.loadPlans() } }
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(minHeight: Theme.Size.target)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
    }

    private func back() {
        if let onClose { return onClose() }
        model.quizIndex = QuizNavigator.index(of: PaywallConfig.showsGuarantee ? "guarantee" : "program") ?? model.quizIndex
        model.funnel = .quiz
    }

    private func purchase() {
        Task {
            if let message = await store.purchase(selection) {
                notice = Notice(title: "Purchase failed", message: message)
            }
        }
    }
}
