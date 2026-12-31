import SwiftUI

/// Offer, trial reminder, how the trial works, plans. The button and the line under it never move;
/// the page above them is wound on like film.
struct TrialPaywall: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL

    /// The page dots belong to the full chain. Opened on the plans alone (from a locked item)
    /// there is one page, so no dots; the row keeps its height so the button does not move.
    private let showsDots: Bool
    @State private var step: PaywallStep
    @State private var selected = PaywallConfig.defaultPlan
    @State private var notice: Notice?
    @State private var isAsking = false
    /// The page's own height, for a picture that leaves the plans in view on a small phone.
    @State private var height: CGFloat = 800
    @State private var topInset: CGFloat = 0
    @State private var turnsPage = false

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

    /// The first three pages are about the trial, so they need a plan that has one. Until the
    /// store has answered, the configured plans decide.
    private var hasTrial: Bool {
        store.plans.isEmpty ? PaywallConfig.plans.contains { $0.trialDays != nil } : trialPlan != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                page
                    .id(step)
                    .transition(FilmAdvance())
            }
            footer
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .overlay(alignment: .top) { topBar }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { topInset = $0 }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        .background(Theme.background)
        .animation(Motion.advance, value: step)
        .environment(\.turnsPage, turnsPage)
        .task { await SamplePicture.prepare(PaywallStep.allCases.flatMap(\.pictures)) }
        .onChange(of: hasTrial, initial: true) { _, hasTrial in
            if !hasTrial { step = .plans }
        }
        .onChange(of: store.plans, initial: true) { _, plans in
            // The default plan may be missing from the store's offering.
            if let first = plans.first, !plans.contains(where: { $0.id == selected }) { selected = first.id }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
        .sensoryFeedback(.selection, trigger: step)
    }

    // MARK: - Pages

    private var page: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                if step.hasHero {
                    SplitHero(scene: step.hero.scene, after: step.hero.after)
                        .frame(height: min(height * 0.29, 250) + topInset)
                }
                content
                    .padding(.horizontal, Theme.Spacing.gutter)
            }
            .padding(.top, step.hasHero ? 0 : topInset + Theme.Size.tap + Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        // The picture runs under the status bar as it is, without the system's blur.
        .scrollEdgeEffectHidden(step.hasHero, for: .top)
        .ignoresSafeArea(edges: .top)
    }

    private var topBar: some View {
        HStack {
            if step == .plans {
                GlyphButton(title: "Close", symbol: "xmark", tint: .white, disc: .black.opacity(0.35), action: onClose)
                    .transition(.opacity)
            }
            Spacer()
            if !step.hasHero {
                Button("Restore") { Task { notice = await store.restore() } }
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .frame(minHeight: Theme.Size.tap)
                    .padding(.trailing, Theme.Spacing.gutter - Theme.Spacing.discGutter)
                    .disabled(store.isWorking)
            }
        }
        .padding(.horizontal, Theme.Spacing.discGutter)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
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
                    Text(selectedPlan?.trialDays != nil ? "Try free for \(DayCount.text(trialDays))" : PaywallConfig.headline)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .id(selected)
                        .transition(Uncovered())
                        .accessibilityAddTraits(.isHeader)
                    Text(PaywallConfig.subheadline)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    Text("Cancel anytime.")
                        .font(Theme.Typeface.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .fixedSize(horizontal: false, vertical: true)
                .animation(Motion.step, value: selected)
                PlanPicker(selected: $selected, trialDays: trialDays)
                    .onChange(of: selected) { turnsPage = false }
                legalLinks
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var footer: some View {
        VStack(spacing: Theme.Spacing.sm) {
            PageDots(count: PaywallStep.allCases.count, current: step.rawValue)
                .opacity(showsDots && hasTrial ? 1 : 0)
            switch step {
            case .offer:
                PrimaryButton(title: "Try it free", style: .ink) { turn(to: .reminder) }
            case .reminder:
                PrimaryButton(title: "Remind me", style: .ink, isLoading: isAsking, action: askForReminder)
            case .timeline:
                PrimaryButton(title: "Continue", style: .ink) { turn(to: .plans) }
            case .plans:
                PrimaryButton(title: ctaTitle, style: .ink, isLoading: store.isWorking,
                              isEnabled: selectedPlan != nil, action: purchase)
            }
            // Same height on every step, so the button above never moves.
            Group {
                if step == .reminder {
                    Button {
                        model.wantsTrialReminder = false
                        turn(to: .timeline)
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

    private func turn(to next: PaywallStep) {
        turnsPage = true
        step = next
    }

    private func askForReminder() {
        isAsking = true
        Task {
            model.wantsTrialReminder = await TrialReminder.requestPermission()
            if !model.wantsTrialReminder {
                notice = Notice(title: "Notifications are off",
                                message: "We cannot remind you. Allow them for \(AppConfig.name) in Settings, or note the day yourself.")
            }
            isAsking = false
            turn(to: .timeline)
        }
    }

    private func purchase() {
        let plan = selectedPlan
        Task {
            notice = await store.purchase(selected)
            if model.entitled, let days = plan?.trialDays, model.wantsTrialReminder {
                await TrialReminder.schedule(trialDays: days, appName: AppConfig.name)
            }
        }
    }
}
