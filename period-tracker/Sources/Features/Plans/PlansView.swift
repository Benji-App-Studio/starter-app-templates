import SwiftUI

/// What Pro adds and what it costs. It can always be closed.
struct PlansView: View {
    let reason: PaywallReason
    let screen: Screen
    let diary: Diary
    let onClose: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var selected = PaywallConfig.plans[0].id
    @State private var notice: Notice?

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose).safeAreaPadding(.top, screen.safeTop).background(Theme.page)
        } else {
            page
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(reason.title).font(Theme.Typeface.number).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    Text(reason.text).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                }
                .padding(.trailing, Theme.Size.hit + Theme.Spacing.xs)
                OpenBook(diary: diary)
                VStack(spacing: Theme.Spacing.xs) {
                    if store.plansFailed {
                        Card(padding: Theme.Spacing.md) {
                            Text("The prices did not load. Check that you are online.").font(Theme.Typeface.note).foregroundStyle(Theme.ink)
                            QuietButton(title: "Try again") { Task { await store.loadPlans() } }.padding(.leading, -Theme.Spacing.md)
                        }
                    } else {
                        ForEach(PaywallConfig.plans) { row($0) }
                    }
                }
                Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                    CardTitle("Pro adds")
                    ForEach(PaywallConfig.features, id: \.self) { line in
                        Label { Text(line).foregroundStyle(Theme.ink) } icon: { Image(systemName: "checkmark").fontWeight(.bold).foregroundStyle(Theme.leaf) }.font(Theme.Typeface.note)
                    }
                    if reason != .general { Text(PaywallConfig.freeLine).font(Theme.Typeface.small).foregroundStyle(Theme.secondary) }
                }
                links
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, screen.safeTop + Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true)
        .scrollHead(reason.title, top: screen.safeTop + Theme.Spacing.xxs, onClose: onClose)
        .safeAreaInset(edge: .bottom, spacing: 0) { foot }
        .background(Theme.page)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .task { if store.plans.isEmpty, !store.isLoadingPlans { await store.loadPlans() } }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private var foot: some View {
        let plan = store.plan(selected)
        return VStack(spacing: Theme.Spacing.xxs) {
            MainButton(title: buyTitle(plan), isWorking: store.isWorking) { Task { notice = await store.purchase(selected) } }
                .disabled(plan == nil)
                .opacity(plan == nil ? 0.5 : 1)
            Text(terms(plan)).font(Theme.Typeface.small).foregroundStyle(Theme.secondary).multilineTextAlignment(.center).dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .padding(.bottom, max(Theme.Spacing.sm, screen.safeBottom))
        .frame(maxWidth: .infinity)
        .background(Theme.page)
        .background(alignment: .top) {
            LinearGradient(colors: [Theme.page.opacity(0), Theme.page], startPoint: .top, endPoint: .bottom).frame(height: 22).offset(y: -22).allowsHitTesting(false)
        }
    }

    private func buyTitle(_ plan: Plan?) -> String {
        guard let plan else { return "Get Pro" }
        return plan.trialDays.map { "Start \($0) free days" } ?? "Get Pro for \(plan.displayPrice)"
    }

    private func terms(_ plan: Plan?) -> String {
        guard let plan else { return "It renews until you cancel it in the App Store." }
        guard let days = plan.trialDays else { return "\(plan.billing), until you cancel it in the App Store." }
        return "\(days) days free, then \(plan.billing), until you cancel it in the App Store."
    }

    private func row(_ config: PlanConfig) -> some View {
        let plan = store.plan(config.id), shown = plan ?? .placeholder(for: config), isOn = selected == config.id, isLarge = textSize.isAccessibilitySize
        let week = plan?.perWeek.map { Text("\($0) a week").font(Theme.Typeface.small).foregroundStyle(Theme.secondary) }
        return Button { selected = config.id } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(isOn ? Theme.accentInk : Theme.secondary).contentTransition(.symbolEffect(.replace))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(shown.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        if !isLarge { Spacer(minLength: Theme.Spacing.xs); week }
                    }
                    Text(plan?.trialDays.map { "\($0) days free, then \(shown.billing)" } ?? shown.billing).font(Theme.Typeface.note).foregroundStyle(Theme.secondary).redacted(reason: plan == nil ? .placeholder : [])
                    if isLarge { week }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: 66)
            .background(Theme.card, in: .rect(cornerRadius: 20))
            .overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(Theme.accentInk, lineWidth: 2).opacity(isOn ? 1 : 0) }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var links: some View {
        RowCard {
            Button { Task { notice = await store.restore() } } label: { SettingRow(symbol: "arrow.clockwise", title: "Restore purchases") }.buttonStyle(SinkStyle())
            RowLine(inset: 40)
            Button { openURL(AppConfig.termsURL) } label: { SettingRow(symbol: "doc.text", title: "Terms of use", opens: "arrow.up.right") }.buttonStyle(SinkStyle())
            RowLine(inset: 40)
            Button { openURL(AppConfig.privacyURL) } label: { SettingRow(symbol: "hand.raised", title: "Privacy", opens: "arrow.up.right") }.buttonStyle(SinkStyle())
        }
    }
}
