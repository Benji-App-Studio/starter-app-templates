import SwiftUI

/// The built-in paywall: the character holding a trophy, a rotating line of what Pro unlocks, the
/// headline, Lifetime and yearly cards, the free-trial switch and the button. Closable with X.
struct CustomPaywall: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var yearlySelected = true
    @State private var trialOn = true
    @State private var remindsTrialEnd = true
    @State private var notice: Notice?

    /// The no-trial yearly package is optional; without it the switch is hidden and the trial applies.
    private var hasTrialChoice: Bool { store.plan(.yearly) != nil && store.plan(.yearlyTrial) != nil }
    private var usesTrial: Bool { yearlySelected && (trialOn || !hasTrialChoice) && trialDays != nil }
    private var selectedID: PlanID {
        guard yearlySelected else { return .lifetime }
        return usesTrial || store.plan(.yearly) == nil ? .yearlyTrial : .yearly
    }
    private var yearly: Plan? { store.plan(.yearlyTrial) ?? store.plan(.yearly) }
    private var trialDays: Int? { store.plan(.yearlyTrial)?.trialDays }
    private var trialEnd: Date { Calendar.current.date(byAdding: .day, value: trialDays ?? 7, to: .now) ?? .now }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                Image("paywall-hero")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.paywallHero * 1.3)
                    .accessibilityHidden(true)
                HighlightTicker()
                Text(PaywallConfig.headline)
                    .font(Theme.Typeface.display)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                plans
                if yearlySelected, hasTrialChoice, trialDays != nil { trialSwitch }
                if usesTrial { trialDetails }
                features
                if typeSize.isAccessibilitySize { legal }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.lg)
            .animation(Motion.quick, value: yearlySelected)
            .animation(Motion.quick, value: usesTrial)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose).padding(Theme.Spacing.sm)
        }
        .safeAreaInset(edge: .bottom) { footer }
        .noticeAlert($notice)
        .haptic(.selection, trigger: selectedID, enabled: settings.haptics)
        .onChange(of: model.entitled) { _, entitled in if entitled { onClose() } }
    }

    @ViewBuilder private var plans: some View {
        if store.isLoadingPlans && store.plans.isEmpty {
            ProgressView().frame(height: 150)
        } else if store.plansFailed {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Plans could not load. Check your connection.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                TextAction(title: "TRY AGAIN", color: Theme.accentInk) { Task { await store.loadPlans() } }
            }
            .frame(height: 150)
        } else {
            VStack(spacing: Theme.Spacing.sm) {
                if let lifetime = store.plan(.lifetime) {
                    PlanCard(title: lifetime.title, price: "\(lifetime.displayPrice), yours for good", isSelected: !yearlySelected) {
                        yearlySelected = false
                    }
                }
                if let yearly {
                    PlanCard(title: yearly.title, price: "\(yearly.displayPrice) per year",
                             compareAt: yearly.displayCompareAtPrice, badge: PaywallConfig.yearlyBadge,
                             isSelected: yearlySelected) {
                        yearlySelected = true
                    }
                }
            }
        }
    }

    private var trialSwitch: some View {
        Toggle(isOn: $trialOn) {
            Text(trialOn ? "\(trialDays ?? 7)-day free trial is on" : "Want to test it first? \(trialDays ?? 7) days free")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
        }
        .tint(Theme.mint)
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.row)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        .transition(.opacity)
    }

    private var trialDetails: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Label("Free until \(trialEnd.formatted(.dateTime.month(.wide).day()))", systemImage: "calendar")
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
            Toggle("Send me a note before the trial ends", isOn: $remindsTrialEnd)
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.secondary)
                .tint(Theme.accent)
        }
        .transition(.opacity)
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(PaywallConfig.features, id: \.title) { feature in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: feature.symbol)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.symbolColumn)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text(feature.text).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Theme.Spacing.md)
    }

    /// The button stays pinned; at accessibility text sizes the small print moves into the scroll so the plans keep the screen.
    private var footer: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PillButton(title: usesTrial ? "Start free trial" : "Continue",
                       isLoading: store.isWorking, isEnabled: store.plan(selectedID) != nil, expands: true, action: purchase)
            if !typeSize.isAccessibilitySize { legal }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private var legal: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(PaywallConfig.footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            ViewThatFits {
                HStack(spacing: Theme.Spacing.xs) { legalLinks }
                VStack(spacing: Theme.Spacing.xxs) { legalLinks }
            }
            .font(Theme.Typeface.tinyLabel)
            .foregroundStyle(Theme.secondary)
        }
    }

    @ViewBuilder private var legalLinks: some View {
        TextAction(title: "RESTORE") { Task { notice = await store.restore() } }
        Link("TERMS", destination: AppConfig.termsURL)
        Link("PRIVACY", destination: AppConfig.privacyURL)
    }

    private func purchase() {
        Task {
            let trial = usesTrial
            if let message = await store.purchase(selectedID) {
                notice = Notice(title: "Purchase failed", message: message)
            } else if trial, remindsTrialEnd, model.entitled {
                await Reminders.scheduleTrialEnd(trialEnd)
            }
        }
    }
}
