import SwiftUI

/// The paywall drawn in the app: the trial timeline, a reminder switch, one button and the price.
struct TrialPaywall: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(FeedSettings.self) private var settings
    @Environment(\.openURL) private var openURL
    @State private var wantsReminder = false
    @State private var notice: Notice?

    private let planID = PaywallConfig.defaultPlan
    private var plan: Plan? { store.plans.first { $0.id == planID } }
    private var trialDays: Int? { plan?.trialDays }

    private var ctaTitle: String {
        if let trialDays { return "Start my \(trialDays)-day free trial" }
        return "Continue"
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    StepHeading(
                        title: trialDays == nil && plan != nil ? PaywallConfig.plainHeadline : PaywallConfig.trialHeadline,
                        subtitle: trialDays == nil && plan != nil ? PaywallConfig.plainSubheadline : PaywallConfig.trialSubheadline
                    )
                    if store.plans.isEmpty && store.plansFailed && !store.isLoadingPlans {
                        PlansUnavailable { Task { await store.loadPlans() } }
                    } else if let trialDays {
                        TrialTimeline(steps: PaywallConfig.timeline(trialDays: trialDays))
                    } else if plan != nil {
                        BenefitList()
                    } else {
                        // Same shape while prices load, so nothing moves when they arrive.
                        TrialTimeline(steps: PaywallConfig.timeline(trialDays: 3))
                            .redacted(reason: .placeholder)
                            .accessibilityLabel("Loading the plan")
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Size.tapTarget + Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            // Long text at large sizes fades out above the controls instead of being cut.
            .mask(LinearGradient(
                stops: [.init(color: .black, location: 0), .init(color: .black, location: 0.94), .init(color: .clear, location: 1)],
                startPoint: .top, endPoint: .bottom
            ))

            controls
        }
        .background(Backdrop())
        .noticeAlert($notice)
        .sensoryFeedback(.impact(weight: .light), trigger: wantsReminder)
    }

    /// The reminder switch, the one button, the price and the three links. Pinned to the bottom
    /// and capped in size so they always fit.
    private var controls: some View {
        VStack(spacing: Theme.Spacing.sm) {
            if trialDays != nil {
                Toggle(PaywallConfig.reminderLabel, isOn: $wantsReminder)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .tint(Theme.success)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.optionRow)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
            }
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: plan != nil, action: purchase)
            priceLine
                .font(Theme.Typeface.caption)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                FooterLink(title: "Restore", alignment: .leading) { Task { notice = await store.restore() } }
                FooterLink(title: "Terms", alignment: .center) { openURL(AppConfig.termsURL) }
                FooterLink(title: "Privacy", alignment: .trailing) { openURL(AppConfig.privacyURL) }
            }
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    @ViewBuilder private var priceLine: some View {
        if let plan {
            if let trialDays {
                Text("Free for \(trialDays) days, then \(plan.displayPrice) a \(plan.period) \(Text("(\(plan.displayPricePerMonth) a month)").foregroundStyle(Theme.muted))")
                    .foregroundStyle(Theme.secondary)
            } else {
                Text("\(plan.displayPrice) a \(plan.period). \(PaywallConfig.footnote)")
                    .foregroundStyle(Theme.secondary)
            }
        } else {
            Text("Free for 0 days, then $00.00 a year")
                .foregroundStyle(Theme.secondary)
                .redacted(reason: .placeholder)
        }
    }

    private func purchase() {
        let days = trialDays
        let remind = wantsReminder
        Task {
            if let message = await store.purchase(planID) {
                notice = Notice(title: "Purchase failed", message: message)
                return
            }
            guard store.isEntitled, let days else { return }
            settings.state.trialStart = .now
            if remind {
                settings.state.trialReminder = await Reminders.scheduleTrialEnding(start: .now, trialDays: days)
            }
        }
    }
}

/// A small text link in the paywall's last row, with a full-height tap target.
private struct FooterLink: View {
    let title: String
    let alignment: Alignment
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: alignment)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}

/// Shown instead of the timeline when the product has no free trial.
private struct BenefitList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(PaywallConfig.benefits) { benefit in
                Label {
                    Text(benefit.text).foregroundStyle(Theme.ink)
                } icon: {
                    Image(systemName: benefit.symbol).foregroundStyle(Theme.accent)
                }
                .font(Theme.Typeface.body)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .background(Theme.surface.opacity(0.75), in: .rect(cornerRadius: Theme.Radius.card))
    }
}
