import SwiftUI

/// What Pro adds and what it costs, on a page on the table. It can always be closed.
struct PlansView: View {
    let reason: PaywallReason
    let layout: TableLayout
    let onClose: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var chosen: PlanID?
    @State private var notice: Notice?

    private var care: Bool { model.profile.needsCare }
    private var configs: [PlanConfig] {
        PaywallConfig.plans.map { $0.id == .twelveMonths && model.redeemedCode != nil ? PaywallConfig.offer : $0 }
    }
    private var selected: PlanID { chosen.flatMap { id in configs.contains { $0.id == id } ? id : nil } ?? configs[0].id }

    var body: some View {
        if store.showsDashboardPaywall {
            DashboardPaywall(onClose: onClose).background(Theme.page)
        } else {
            page
        }
    }

    private var page: some View {
        TablePanel(layout: layout) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(reason.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
                            .padding(.trailing, Theme.Size.hit).accessibilityAddTraits(.isHeader)
                        Text(reason.text(care: care)).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                            .padding(.trailing, Theme.Spacing.xl)
                    }
                    if care || reason == .recipes { PlateRow() } else { LengthShelf() }
                    VStack(spacing: Theme.Spacing.xs) {
                        if store.plansFailed {
                            Card(padding: Theme.Spacing.md) {
                                Text("The prices did not load. Check that you are online.").font(Theme.Typeface.note).foregroundStyle(Theme.ink)
                                QuietButton(title: "Try again") { Task { await store.loadPlans() } }.padding(.leading, -Theme.Spacing.md)
                            }
                        } else {
                            ForEach(configs) { config in row(config) }
                        }
                    }
                    Card(padding: Theme.Spacing.md, spacing: Theme.Spacing.sm) {
                        CardTitle("Pro adds")
                        ForEach(PaywallConfig.features(care: care), id: \.self) { line in
                            Label { Text(line).foregroundStyle(Theme.ink) } icon: { Image(systemName: "checkmark").fontWeight(.bold).foregroundStyle(Theme.honeyInk) }
                                .font(Theme.Typeface.note)
                        }
                    }
                    links
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .scrollHead(reason.title, top: Theme.Spacing.sm, onClose: onClose)
        } foot: {
            VStack(spacing: Theme.Spacing.xxs) {
                MainButton(title: buyTitle, isWorking: store.isWorking, action: buy)
                    .disabled(store.plan(selected) == nil)
                    .opacity(store.plan(selected) == nil ? 0.5 : 1)
                Text(store.plan(selected).map { "\($0.billing), until you cancel it in the App Store." } ?? "It renews until you cancel it in the App Store.")
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .font(Theme.Typeface.small).foregroundStyle(Theme.secondary).multilineTextAlignment(.center)
            }
        }
        .task { if store.plans.isEmpty, !store.isLoadingPlans { await store.loadPlans() } }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: selected)
    }

    private func row(_ config: PlanConfig) -> some View {
        let plan = store.plan(config.id), shown = plan ?? .placeholder(for: config), isOn = selected == config.id
        let perMonth = plan?.perMonth.map { Text($0).font(Theme.Typeface.note.weight(.semibold)).foregroundStyle(Theme.ink) }
        return Button { chosen = config.id } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(isOn ? Theme.accentInk : Theme.secondary)
                    .contentTransition(.symbolEffect(.replace))
                VStack(alignment: .leading, spacing: 2) {
                    Text(shown.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Text(shown.billing).font(Theme.Typeface.note).foregroundStyle(Theme.secondary).redacted(reason: plan == nil ? .placeholder : [])
                    // In large text it stands under the words: beside them "months" would break.
                    if textSize.isAccessibilitySize { perMonth }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !textSize.isAccessibilitySize { perMonth }
            }
            .padding(Theme.Spacing.md)
            .frame(minHeight: 66)
            .background(Theme.card, in: .rect(cornerRadius: 22))
            .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.accentInk, lineWidth: 2).opacity(isOn ? 1 : 0) }
            .contentShape(.rect)
        }
        .buttonStyle(SinkStyle())
        .animation(Motion.quick, value: isOn)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var links: some View {
        RowCard {
            if model.redeemedCode == nil {
                Button { navigator.sheet = .code } label: { SettingRow(symbol: "ticket", title: "I have a code") }.buttonStyle(SinkStyle())
                RowLine(inset: 40)
            }
            Button { Task { notice = await store.restore() } } label: { SettingRow(symbol: "arrow.clockwise", title: "Restore purchases") }.buttonStyle(SinkStyle())
            RowLine(inset: 40)
            Button { openURL(AppConfig.termsURL) } label: { SettingRow(symbol: "doc.text", title: "Terms of use", opens: "arrow.up.right") }.buttonStyle(SinkStyle())
            RowLine(inset: 40)
            Button { openURL(AppConfig.privacyURL) } label: { SettingRow(symbol: "hand.raised", title: "Privacy", opens: "arrow.up.right") }.buttonStyle(SinkStyle())
        }
    }

    private var buyTitle: String {
        guard let plan = store.plan(selected) else { return "Get Pro" }
        return "Get Pro for \(plan.displayPrice)"
    }

    private func buy() {
        Task { notice = await store.purchase(selected) }
    }
}

/// Every length side by side. The long ones, which Pro adds, are lit one after another.
private struct LengthShelf: View {
    var body: some View {
        Card(padding: Theme.Spacing.md, spacing: 0) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(Array(FastingProtocol.all.enumerated()), id: \.element.id) { index, plan in
                    VStack(spacing: 0) {
                        MiniCandle(height: CGFloat(plan.fastHours) * 2.7 - 6, width: 17, isLit: plan.isPro, delay: 0.45 + Double(index - 6) * 0.16)
                            .frame(height: 76, alignment: .bottom)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            RoundedRectangle(cornerRadius: 4)
                .fill(LinearGradient(colors: [Color(hex: 0xC99A6B), Color(hex: 0xA97646)], startPoint: .top, endPoint: .bottom))
                .frame(height: 9).padding(.horizontal, -4)
            HStack(spacing: 0) {
                ForEach(FastingProtocol.all) { plan in
                    Text("\(plan.fastHours)").font(Theme.Typeface.mark).foregroundStyle(plan.isPro ? Theme.honeyInk : Theme.secondary).frame(maxWidth: .infinity)
                }
            }
            .padding(.top, 7)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Candles of 12 to 18 hours are free. Candles of 20 to 23 hours are part of Pro.")
    }
}

/// The plates that Pro opens.
private struct PlateRow: View {
    var body: some View {
        Card(padding: Theme.Spacing.md, spacing: 0) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(RecipesConfig.recipes.filter { !$0.isFree }.prefix(3)) { recipe in
                    Image(recipe.image).resizable().scaledToFit().frame(maxWidth: .infinity).frame(height: 92)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
