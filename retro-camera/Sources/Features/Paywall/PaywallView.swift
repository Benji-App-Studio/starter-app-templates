import SwiftUI

/// The soft paywall. After onboarding it runs the reference's four steps (offer, trial reminder,
/// how the trial works, plans); from a locked film or tool it opens straight on the plans.
/// Either way it can be closed. With a RevenueCat key and `PaywallConfig.style == .revenueCat`,
/// the dashboard paywall is shown instead.
struct PaywallView: View {
    var fullChain = false
    let onClose: () -> Void

    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall()
                .overlay(alignment: .topLeading) { CloseButton(action: onClose) }
        } else {
            TrialPaywall(startStep: fullChain ? .offer : .plans, onClose: onClose)
        }
    }
}

enum PaywallStep: Int, CaseIterable {
    case offer, reminder, timeline, plans
}

private struct TrialPaywall: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var step: PaywallStep
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var isAsking = false
    @State private var scroll = ScrollPosition(edge: .top)

    init(startStep: PaywallStep, onClose: @escaping () -> Void) {
        self.onClose = onClose
        _step = State(initialValue: startStep)
    }

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }
    private var trialPlan: Plan? { store.plans.first { $0.trialDays != nil } }
    private var trialDays: Int {
        trialPlan?.trialDays ?? PaywallConfig.plans.compactMap(\.trialDays).first ?? 3
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if step == .plans {
                    CloseButton(action: onClose).transition(.opacity)
                }
                Spacer()
            }
            .frame(height: Theme.Size.tap)
            .padding(.horizontal, Theme.Spacing.xs)

            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    content
                    // At the largest text sizes the fine print scrolls with the plans, so the
                    // pinned footer is only the button.
                    if step == .plans && typeSize.isAccessibilitySize { planFinePrint }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .scrollPosition($scroll)
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: step) { scroll.scrollTo(edge: .top) }

            footer
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.background)
        .animation(Motion.step, value: step)
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.selection, trigger: step)
    }

    // MARK: - Steps

    @ViewBuilder
    private var content: some View {
        switch step {
        case .offer:
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                BeforeAfter(sample: "sample-beach", before: EditRecipe(presetID: "original", crop: .fourFive),
                            after: EditRecipe(presetID: "peach160", light: .leak, frame: .border, crop: .fourFive),
                            showsAfter: true)
                    .frame(height: 340)
                    .frame(maxWidth: .infinity)
                StepText(title: PaywallConfig.offerTitle, line: PaywallConfig.offerBody)
                Label("No payment due now", systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .symbolRenderingMode(.multicolor)
            }
        case .reminder:
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 64))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 160, height: 160)
                    .background(Theme.raised, in: .circle)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Theme.Spacing.section)
                    .accessibilityHidden(true)
                StepText(title: PaywallConfig.reminderTitle, line: PaywallConfig.reminderBody)
            }
        case .timeline:
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                StepText(title: "How the free trial works", line: "No surprises. You can cancel at any point.")
                TrialTimeline(trialDays: trialDays, price: trialPriceLine, remind: model.wantsTrialReminder)
            }
            .padding(.top, Theme.Spacing.md)
        case .plans:
            PlanPicker(selected: $selected, trialDays: trialDays)
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch step {
        case .offer:
            PrimaryButton(title: "Try it free") { step = .reminder }
        case .reminder:
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Remind me", isLoading: isAsking, action: askForReminder)
                Button("Not now") {
                    model.wantsTrialReminder = false
                    step = .timeline
                }
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(minHeight: Theme.Size.tap)
            }
        case .timeline:
            PrimaryButton(title: "Continue") { step = .plans }
        case .plans:
            VStack(spacing: Theme.Spacing.sm) {
                PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: selectedPlan != nil, action: purchase)
                if !typeSize.isAccessibilitySize { planFinePrint }
            }
        }
    }

    private var planFinePrint: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.lg) { legalLinks }
                VStack(spacing: 0) { legalLinks }
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .disabled(store.isWorking)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var legalLinks: some View {
        Group {
            Button("Restore") { Task { notice = await store.restore() } }
            Button("Terms") { openURL(AppConfig.termsURL) }
            Button("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .lineLimit(1)
        .frame(minHeight: Theme.Size.tap)
    }

    private var ctaTitle: String {
        if let days = selectedPlan?.trialDays { return "Start my \(days)-day free trial" }
        return "Continue"
    }

    private var trialPriceLine: String {
        if let plan = trialPlan { return "\(plan.displayPrice) a \(plan.period)" }
        return "the weekly price"
    }

    // MARK: - Actions

    private func askForReminder() {
        isAsking = true
        Task {
            model.wantsTrialReminder = await TrialReminder.requestPermission()
            isAsking = false
            step = .timeline
        }
    }

    private func purchase() {
        let plan = selectedPlan
        Task {
            if let message = await store.purchase(selected) {
                notice = Notice(title: "Purchase failed", message: message)
            } else if model.entitled, let days = plan?.trialDays, model.wantsTrialReminder {
                await TrialReminder.schedule(trialDays: days, appName: AppConfig.name)
            }
        }
    }
}

private struct StepText: View {
    let title: String
    let line: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(line)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button("Close", systemImage: "xmark", action: action)
            .labelStyle(.iconOnly)
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.secondary)
            .frame(width: Theme.Size.tap, height: Theme.Size.tap)
    }
}
