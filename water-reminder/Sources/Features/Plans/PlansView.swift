import SwiftUI

/// The plans, under the surface of the same water: what Pro adds, two prices, and the day of the first payment.
/// With a RevenueCat key and `PaywallConfig.style == .revenueCat`, the page from the RevenueCat dashboard is shown.
struct PlansView: View {
    let reason: PaywallReason
    let layout: TodayLayout
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose)
        } else {
            WaterPlans(reason: reason, layout: layout, onClose: onClose)
        }
    }
}

private struct WaterPlans: View {
    let reason: PaywallReason
    let layout: TodayLayout
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(PurchaseStore.self) private var store
    @Environment(WaterBody.self) private var water
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var chosen = PlanID.yearlyTrial
    @State private var remindsMe = true
    @State private var notice: Notice?

    /// Small phones and large text: everything is under water and scrolls.
    private var isFlooded: Bool { layout.height < 740 || textSize > .xxLarge }
    private var surface: CGFloat { layout.safeTop + 236 }
    private var plan: Plan? { store.plan(chosen) }
    private var trialDays: Int? { plan?.trialDays }
    private var firstPayment: Date { Calendar.current.date(byAdding: .day, value: trialDays ?? 0, to: .now) ?? .now }

    var body: some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: isFlooded ? 48 : 236)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    if isFlooded { PlansWords(reason: reason).environment(\.isUnderWater, true) }
                    features
                    plans
                    if let trialDays { trial(trialDays) }
                }
                .foregroundStyle(.white)
                .padding(.top, isFlooded ? Theme.Spacing.sm : 32)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .scrollEdgeEffectHidden(true, for: .all)
            .mask(SoftEdges())
            foot
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .background(alignment: .topLeading) {
            if !isFlooded {
                Submerged(water: water) {
                    PlansWords(reason: reason)
                        .containerRelativeFrame(.horizontal, alignment: .leading) { width, _ in width * 0.56 }
                        .padding(.leading, Theme.Spacing.gutter)
                        .padding(.top, layout.safeTop + 48)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .topLeading) {
            CloseButton(action: onClose).padding(.leading, Theme.Spacing.sm)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .onAppear {
            water.hasBottle = false
            water.friendPlace = 0.815
            water.friendHeight = 164
            water.stand(at: isFlooded ? -140 : surface)
        }
        .onChange(of: isFlooded) { water.stand(at: isFlooded ? -140 : surface) }
        .onChange(of: model.entitled) { _, isPro in if isPro { onClose() } }
        .noticeAlert($notice)
        .haptic(.selection, trigger: chosen, enabled: settings.haptics)
    }

    private var features: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(PaywallConfig.features, id: \.self) { feature in
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Image(systemName: "checkmark").font(.footnote.weight(.heavy))
                    Text(feature).font(Theme.Typeface.note.weight(.semibold))
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder private var plans: some View {
        if store.plansFailed {
            VStack(alignment: .leading, spacing: 0) {
                Text("The prices could not load. Check your connection.").font(Theme.Typeface.note)
                QuietButton(title: "Try again") { Task { await store.loadPlans() } }.padding(.leading, -Theme.Spacing.md)
            }
            .frame(minHeight: 140, alignment: .leading)
        } else {
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(PaywallConfig.plans.reversed()) { config in
                    card(store.plan(config.id) ?? .placeholder(for: config))
                }
            }
            .redacted(reason: store.plans.isEmpty ? .placeholder : [])
        }
    }

    private func card(_ plan: Plan) -> some View {
        let isChosen = plan.id == chosen
        return Button { chosen = plan.id } label: {
            HStack(spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title).font(Theme.Typeface.heading)
                    Text(price(plan)).font(Theme.Typeface.note)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isChosen ? Color(hex: 0x0B2A38) : .white)
            }
            .foregroundStyle(isChosen ? Color(hex: 0x0B2A38) : .white)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: 64)
            .background(isChosen ? .white : .white.opacity(0.08), in: .rect(cornerRadius: Theme.Radius.tile))
            .overlay {
                if !isChosen { RoundedRectangle(cornerRadius: Theme.Radius.tile).strokeBorder(.white.opacity(0.55), lineWidth: 1.5) }
            }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private func price(_ plan: Plan) -> String {
        if plan.id == .lifetime { return "\(plan.displayPrice) once, no renewal" }
        guard let days = plan.trialDays else { return "\(plan.displayPrice) a year" }
        return "\(days) days free, then \(plan.displayPrice) a year"
    }

    private func trial(_ days: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("First payment on \(firstPayment.formatted(.dateTime.weekday(.wide).day().month(.wide))). Nothing before.")
                .font(Theme.Typeface.note)
            if days > 2 {
                Button { remindsMe.toggle() } label: {
                    Label("Remind me two days before", systemImage: remindsMe ? "checkmark.square.fill" : "square")
                        .font(Theme.Typeface.note.weight(.semibold))
                        .frame(minHeight: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(SinkStyle())
                .accessibilityAddTraits(remindsMe ? .isSelected : [])
            }
        }
    }

    private var foot: some View {
        VStack(spacing: 0) {
            MainButton(title: buttonTitle, isWorking: store.isWorking, action: buy)
                .disabled(plan == nil)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) { legal }
                VStack(spacing: 0) { legal }
            }
            .font(Theme.Typeface.small.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .foregroundStyle(.white)
        .padding(.bottom, layout.safeBottom > 0 ? 0 : Theme.Spacing.xxs)
    }

    @ViewBuilder private var legal: some View {
        link("Restore") { Task { notice = await store.restore() } }
        link("Terms") { openURL(AppConfig.termsURL) }
        link("Privacy") { openURL(AppConfig.privacyURL) }
    }

    private func link(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).padding(.horizontal, Theme.Spacing.md).frame(minHeight: Theme.Size.hit).contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .disabled(store.isWorking)
    }

    private var buttonTitle: String {
        guard let plan else { return "Continue" }
        if let trialDays { return "Start \(trialDays) days free" }
        return plan.id == .lifetime ? "Buy once for \(plan.displayPrice)" : "Start for \(plan.displayPrice) a year"
    }

    private func buy() {
        Task {
            let end = trialDays.map { _ in firstPayment }
            if let message = await store.purchase(chosen) {
                notice = Notice(title: "Not finished", message: message)
            } else if model.entitled, remindsMe, let end {
                await Reminders.scheduleTrialEnd(end)
            }
        }
    }
}

private struct PlansWords: View {
    let reason: PaywallReason
    @Environment(\.isUnderWater) private var isUnderWater

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(reason.title)
                .font(Theme.Typeface.title)
                .accessibilityAddTraits(.isHeader)
            Text(reason.text)
                .font(Theme.Typeface.note)
        }
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(isUnderWater ? .white : Theme.ink)
    }
}
