import SwiftUI

/// The soft paywall. After onboarding it runs four steps (offer, trial reminder,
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

    /// The page dots belong to the full chain. Opened on the plans alone (from a locked item)
    /// there is one page, so no dots; the row keeps its height so the button does not move.
    private let showsDots: Bool
    @State private var step: PaywallStep
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var isAsking = false
    @State private var scroll = ScrollPosition(edge: .top)
    @State private var topInset: CGFloat = 0

    init(startStep: PaywallStep, onClose: @escaping () -> Void) {
        self.onClose = onClose
        showsDots = startStep == PaywallStep.allCases.first
        _step = State(initialValue: startStep)
    }

    private var selectedPlan: Plan? { store.plans.first { $0.id == selected } }
    private var trialPlan: Plan? { store.plans.first { $0.trialDays != nil } }
    private var trialDays: Int {
        trialPlan?.trialDays ?? PaywallConfig.plans.compactMap(\.trialDays).first ?? 3
    }
    private var hasHero: Bool { step == .timeline || step == .plans }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    if hasHero {
                        SplitHero(scene: step == .plans ? "scene-window" : "scene-coast",
                                  after: step == .plans ? EditRecipe(presetID: "peach160", light: .leak, lightAmount: 0.45)
                                                        : EditRecipe(presetID: "honey200"))
                            .frame(height: 250 + topInset)
                    }
                    content
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.top, hasHero ? 0 : topInset + Theme.Size.tap + Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.lg)
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .scrollPosition($scroll)
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
            .onChange(of: step) { scroll.scrollTo(edge: .top) }

            footer
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .overlay(alignment: .top) { topBar }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
        .background(Theme.background)
        .animation(Motion.step, value: step)
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.selection, trigger: step)
    }

    // MARK: - Parts

    private var topBar: some View {
        HStack {
            if step == .plans {
                GlyphButton(title: "Close", symbol: "xmark", tint: .white, disc: .black.opacity(0.35), action: onClose)
                    .transition(.opacity)
            }
            Spacer()
            if !hasHero {
                Button("Restore") { Task { notice = await store.restore() } }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: Theme.Size.tap)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .disabled(store.isWorking)
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .offer:
            VStack(spacing: Theme.Spacing.xl) {
                CenteredTitle(PaywallConfig.offerTitle)
                FittedArt(size: CGSize(width: 240, height: 460)) { PhoneMock() }
                    .frame(height: 380)
                NoPaymentLine()
            }
        case .reminder:
            VStack(spacing: Theme.Spacing.xl) {
                CenteredTitle(PaywallConfig.reminderTitle)
                ReminderBell()
                    .padding(.vertical, Theme.Spacing.lg)
                Text(PaywallConfig.reminderBody)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                NoPaymentLine()
            }
        case .timeline:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("How your free trial works")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                TrialTimeline(trialDays: trialDays, price: trialPriceLine, remind: model.wantsTrialReminder)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .plans:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(selectedPlan?.trialDays != nil ? "Try free for \(trialDays) days" : PaywallConfig.headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    Text("Cancel anytime.")
                        .font(Theme.Typeface.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                PlanPicker(selected: $selected, trialDays: trialDays)
                legalLinks
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PageDots(count: PaywallStep.allCases.count, current: step.rawValue)
                .opacity(showsDots ? 1 : 0)
                .accessibilityHidden(!showsDots)
            switch step {
            case .offer:
                PrimaryButton(title: "Try it free", style: .ink) { step = .reminder }
            case .reminder:
                PrimaryButton(title: "Remind me", style: .ink, isLoading: isAsking, action: askForReminder)
            case .timeline:
                PrimaryButton(title: "Continue", style: .ink) { step = .plans }
            case .plans:
                PrimaryButton(title: ctaTitle, style: .ink, isLoading: store.isWorking,
                              isEnabled: selectedPlan != nil, action: purchase)
            }
            // Same height on every step, so the button above never moves.
            Group {
                if step == .reminder {
                    Button {
                        model.wantsTrialReminder = false
                        step = .timeline
                    } label: {
                        Text("Not now")
                            .foregroundStyle(Theme.secondary)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .frame(minHeight: Theme.Size.tap)
                            .contentShape(.rect)
                    }
                } else {
                    Text(PaywallConfig.footnote)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
            }
            .font(Theme.Typeface.caption)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
    }

    private var legalLinks: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xl) { links }
            VStack(spacing: 0) { links }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(Theme.secondary)
        .frame(maxWidth: .infinity)
        .disabled(store.isWorking)
    }

    @ViewBuilder
    private var links: some View {
        legalLink("Terms of Use") { openURL(AppConfig.termsURL) }
        legalLink("Restore") { Task { notice = await store.restore() } }
        legalLink("Privacy") { openURL(AppConfig.privacyURL) }
    }

    private func legalLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .underline()
                .lineLimit(1)
                .frame(minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
    }

    private var ctaTitle: String {
        if let plan = selectedPlan, plan.trialDays == nil { return "Subscribe for \(plan.displayPrice) a \(plan.period)" }
        return "Start my free trial"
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

private struct CenteredTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Theme.Typeface.hero)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct NoPaymentLine: View {
    var body: some View {
        Label("No payment due now", systemImage: "checkmark")
            .font(Theme.Typeface.callout.weight(.semibold))
            .foregroundStyle(Theme.ink)
    }
}

/// A big bell with a badge: the reminder we will send.
private struct ReminderBell: View {
    var body: some View {
        Image(systemName: "bell.fill")
            .font(.system(size: 96))
            .foregroundStyle(Theme.muted.opacity(0.55))
            .overlay(alignment: .topTrailing) {
                Text("1")
                    .font(.system(size: 22, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Theme.accent, in: .circle)
                    .overlay(Circle().strokeBorder(Theme.background, lineWidth: 3))
                    .offset(x: 12, y: -8)
            }
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

/// Where you are in the paywall's steps.
private struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == current ? Theme.ink : Theme.ink.opacity(0.2))
                    .frame(width: 6, height: 6)
            }
        }
        .accessibilityHidden(true)
    }
}

struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        GlyphButton(title: "Close", symbol: "xmark", tint: Theme.secondary, action: action)
    }
}
