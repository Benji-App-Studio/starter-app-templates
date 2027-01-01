import SwiftData
import SwiftUI

/// Everything there is, minus what is owed: the accounts for every day on one card, savings as
/// envelopes, and debts with a tally of what is paid off.
struct AccountsView: View {
    @Binding var path: [Route]

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Account.order) private var accounts: [Account]
    /// Balances follow the entries, and only a query makes the page follow them too.
    @Query private var entries: [Entry]
    @Namespace private var namespace
    @State private var creates = false

    var body: some View {
        let worth = accounts.reduce(0) { $0 + $1.balance }
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    HStack {
                        Text("Accounts")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        IconButton(symbol: "plus", label: "New account", action: create)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .frame(minHeight: Theme.Size.hit + 12)
                    .padding(.top, Theme.Spacing.xs)
                    VStack(alignment: .leading, spacing: -4) {
                        Text("All together")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        RollingMoney(value: worth)
                            .font(Theme.Typeface.hero)
                            .foregroundStyle(worth < -0.004 ? Theme.over : Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .accessibilityElement(children: .combine)
                    .padding(.top, -Theme.Spacing.sm)
                    if accounts.count > 1 {
                        WashButton(title: "Move money between accounts", symbol: "arrow.left.arrow.right") { model.entrySheet = .new(.transfer) }
                    }
                    ForEach(AccountGroup.allCases) { group in
                        let own = accounts.filter { $0.type.group == group }
                        if !own.isEmpty {
                            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                                GroupTitle(group.title)
                                if group == .savings { savings(own) } else { rows(own) }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.tabClearance)
            }
            .scrollIndicators(.hidden)
            .scrollEdgeEffectHidden(true, for: .top)
            .clockGround()
            .paperBackground()
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: namespace)
        }
        .sheet(isPresented: $creates) { AccountEditor(account: nil) }
    }

    private func savings(_ own: [Account]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md, alignment: .top), count: typeSize.isAccessibilitySize ? 1 : 2),
                  spacing: Theme.Spacing.lg) {
            ForEach(Array(own.enumerated()), id: \.element.id) { index, account in
                Button { path.append(.account(account)) } label: {
                    VStack(spacing: 2) {
                        SavingsEnvelope(account: account, place: index)
                            .padding(.bottom, Theme.Spacing.xxs)
                        Text(account.name)
                            .font(Theme.Typeface.name)
                            .foregroundStyle(Theme.ink)
                        Text(model.money(account.balance))
                            .font(Theme.Typeface.callout.monospacedDigit().weight(.semibold))
                            .foregroundStyle(account.balance < 0 ? Theme.over : Theme.ink)
                        if let goal = account.goal, goal > 0 {
                            Text(account.balance >= goal ? "Goal reached" : "of \(model.money(goal))")
                                .font(Theme.Typeface.footnote)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .contentShape(.rect)
                    .accessibilityElement(children: .combine)
                }
                .buttonStyle(PressStyle())
                .matchedTransitionSource(id: Route.account(account), in: namespace)
            }
        }
    }

    private func rows(_ own: [Account]) -> some View {
        VStack(spacing: 0) {
            ForEach(own) { account in
                Button { path.append(.account(account)) } label: { AccountRow(account: account) }
                    .buttonStyle(PressStyle())
                    .matchedTransitionSource(id: Route.account(account), in: namespace)
                if account.id != own.last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
            }
        }
        .rowsCard()
    }

    private func create() {
        if model.canAddAccount(count: accounts.count) { creates = true } else { model.paywallRequest = .accounts }
    }
}

/// An account for every day, or a debt with its tally.
private struct AccountRow: View {
    @Environment(AppModel.self) private var model
    let account: Account

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            MoneyRow(symbol: account.type.symbol, colorIndex: account.type.group == .debt ? 0 : 5, amount: model.money(account.balance),
                     tint: account.balance < 0 ? Theme.over : Theme.ink, opens: true) {
                Text(account.name)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                if account.name != account.type.title {
                    Text(account.type.title)
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                }
            }
            if let progress = account.progress, let goal = account.goal {
                TickBar(fraction: progress, height: 16, color: Theme.color(0))
                Text("\(progress.formatted(.percent.precision(.fractionLength(0)))) of \(model.money(goal)) paid off")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: 60)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
