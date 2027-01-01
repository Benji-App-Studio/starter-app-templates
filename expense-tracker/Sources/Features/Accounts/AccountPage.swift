import SwiftData
import SwiftUI

/// One account: what is in it, how far it is to the goal, and everything that went in and out.
struct AccountPage: View {
    let account: Account

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query(sort: Entry.newestFirst) private var entries: [Entry]
    @Query private var accounts: [Account]
    @State private var edits = false
    @State private var shownCount = 40

    private var group: AccountGroup { account.type.group }

    var body: some View {
        if accounts.contains(where: { $0.id == account.id }) {
            page
        } else {
            // The account was deleted while its page was open.
            PaperBackground().onAppear { dismiss() }
        }
    }

    private var page: some View {
        let own = entries.filter { $0.account?.id == account.id || $0.toAccount?.id == account.id }
        return ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(spacing: Theme.Spacing.xs) {
                    if group == .savings {
                        SavingsEnvelope(account: account).frame(maxWidth: 220)
                    }
                    Text(account.name)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    RollingMoney(value: account.balance)
                        .font(Theme.Typeface.hero)
                        .foregroundStyle(account.balance < -0.004 ? Theme.over : Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    if let line = goalLine {
                        Text(line)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                    if group == .debt, let progress = account.progress {
                        TickBar(fraction: progress, color: Theme.color(0))
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                HStack(spacing: Theme.Spacing.xs) {
                    if accounts.count > 1 {
                        WashButton(title: "Move money", symbol: "arrow.left.arrow.right") { model.entrySheet = .transfer(account) }
                    }
                    WashButton(title: "Change", symbol: "pencil") { edits = true }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    GroupTitle(own.isEmpty ? "No entries yet" : "In and out")
                    if !own.isEmpty {
                        LazyVStack(spacing: 0) {
                            ForEach(own.prefix(shownCount)) { entry in
                                EntryRow(entry: entry, showsDate: true, account: account) { model.entrySheet = .edit(entry) }
                                if entry.id != own.prefix(shownCount).last?.id { RowRule(inset: Theme.Size.disc + Theme.Spacing.sm) }
                            }
                        }
                        .rowsCard()
                    }
                    if own.count > shownCount {
                        QuietButton(title: "Show more", color: Theme.accentInk) { shownCount += 100 }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .paperBackground()
        .toolbar { ToolbarItem(placement: .principal) { BarTitle(account.type.title) } }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $edits) { AccountEditor(account: account) }
    }

    private var goalLine: String? {
        guard let goal = account.goal, goal > 0 else { return nil }
        switch group {
        case .debt:
            return "\(model.money(max(goal - abs(min(account.balance, 0)), 0))) of \(model.money(goal)) paid off"
        case .savings, .spending:
            return account.balance >= goal ? "You reached your goal of \(model.money(goal))." : "\(model.money(goal - account.balance)) to go until \(model.money(goal))"
        }
    }
}
