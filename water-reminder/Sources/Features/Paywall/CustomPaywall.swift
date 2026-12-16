import SwiftUI

/// The built-in paywall: art and a check line that change together through what Pro unlocks, the
/// headline, the Lifetime and yearly cards (the chosen yearly card carries the trial terms), the
/// free-trial switch and the big button. Closable with X.
struct CustomPaywall: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                VStack(spacing: Theme.Spacing.xs) {
                    HighlightTicker(animates: settings.animations && !reduceMotion)
                    Text(PaywallConfig.headline)
                        .font(Theme.Typeface.title2)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                }
                plans
                    .padding(.top, Theme.Spacing.md)
                if yearlySelected, hasTrialChoice, trialDays != nil { trialSwitch }
                features
                if typeSize.isAccessibilitySize { legal }
            }
            .padding(.horizontal, Theme.Spacing.paywallGutter)
            .padding(.top, Theme.Size.closeButton + Theme.Spacing.md)
            .padding(.bottom, Theme.Spacing.lg)
            .animation(Motion.quick, value: yearlySelected)
            .animation(Motion.quick, value: usesTrial)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose)
                .padding(.trailing, Theme.Spacing.md)
                .padding(.top, Theme.Spacing.xs)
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
                    PlanCard(title: "\(lifetime.title), pay once", price: "\(lifetime.displayPrice) · no renewals",
                             isSelected: !yearlySelected) {
                        yearlySelected = false
                    }
                }
                if let yearly {
                    PlanCard(title: "Save with yearly", price: "\(yearly.displayPrice) per year",
                             compareAt: yearly.displayCompareAtPrice, note: "Cancel anytime",
                             badge: PaywallConfig.yearlyBadge, isSelected: yearlySelected) {
                        yearlySelected = true
                    } extra: {
                        if usesTrial { trialTerms }
                    }
                }
            }
        }
    }

    /// Inside the chosen yearly card: when the first payment is, and the reminder before it.
    private var trialTerms: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label {
                Text("No payment until \(trialEnd.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))")
            } icon: {
                checkDisc(on: true)
            }
            Button { remindsTrialEnd.toggle() } label: {
                Label {
                    Text("Remind me before the trial ends")
                } icon: {
                    checkDisc(on: remindsTrialEnd)
                }
                .frame(minHeight: Theme.Size.hit - Theme.Spacing.sm)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(remindsTrialEnd ? .isSelected : [])
        }
        .font(Theme.Typeface.callout.weight(.semibold))
        .foregroundStyle(Theme.ink)
    }

    private func checkDisc(on: Bool) -> some View {
        Image(systemName: on ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(on ? Theme.accent : Theme.muted)
            .contentTransition(.symbolEffect(.replace))
    }

    private var trialSwitch: some View {
        Toggle(isOn: $trialOn) {
            Text(trialOn ? "\(trialDays ?? 7)-day free trial is on" : "Try it free for \(trialDays ?? 7) days")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
        }
        .tint(Theme.toggleOn)
        .padding(.leading, Theme.Spacing.lg)
        .padding(.trailing, Theme.Spacing.md)
        .frame(minHeight: Theme.Size.row + Theme.Spacing.xs)
        .background(Theme.surface, in: .capsule)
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
        VStack(spacing: Theme.Spacing.xs) {
            PillButton(title: usesTrial ? "Start my \(trialDays ?? 7) days free" : "Continue",
                       tint: usesTrial ? Theme.button : Theme.accent, foreground: usesTrial ? Theme.onButton : .white,
                       isLoading: store.isWorking, isEnabled: store.plan(selectedID) != nil, expands: true,
                       height: Theme.Size.pillButtonLarge, font: Theme.Typeface.buttonLarge, tracking: 0,
                       action: purchase)
                .animation(Motion.quick, value: usesTrial)
            if !typeSize.isAccessibilitySize { legal }
        }
        .padding(.horizontal, Theme.Spacing.paywallGutter)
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
