import SwiftData
import SwiftUI

/// NET WORTH in large italic serif, a dashed card per account (with a goal bar for savings and
/// debt), TRANSFER BALANCE and CREATE NEW ACCOUNT.
struct AccountsView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Account.order) private var accounts: [Account]
    @State private var editing: Account?
    @State private var creates = false
    @State private var sheet: EntrySheet?

    var body: some View {
        let netWorth = accounts.reduce(0) { $0 + $1.balance }
        VStack(spacing: 0) {
            NavTitle("Accounts")
                .frame(minHeight: Theme.Size.hit)
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        CaptionText("Net worth", highlight: Theme.highlightExpenses)
                            .padding(.bottom, Theme.Spacing.xxs)
                        Text(model.money(netWorth))
                            .font(Theme.Typeface.numeral)
                            .foregroundStyle(netWorth < 0 ? Theme.over : Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .contentTransition(.numericText(value: netWorth))
                    }
                    .accessibilityElement(children: .combine)
                    .padding(.bottom, Theme.Spacing.xs)

                    ForEach(accounts) { account in
                        Button { editing = account } label: {
                            AccountCard(account: account)
                        }
                        .buttonStyle(PressStyle())
                    }

                    Button("Transfer balance") { sheet = .new(.transfer) }
                        .buttonStyle(.outline)
                        .disabled(accounts.count < 2)
                        .padding(.top, Theme.Spacing.xs)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollIndicators(.hidden)

            Button("Create new account", action: create)
                .buttonStyle(.solid)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.md)
        }
        .paperBackground()
        .sheet(item: $editing) { AccountEditor(account: $0) }
        .sheet(isPresented: $creates) { AccountEditor(account: nil) }
        .entryEditor($sheet)
    }

    private func create() {
        if accounts.count >= FreeTier.accountLimit, !model.entitled {
            model.presentsPaywall = true
        } else {
            creates = true
        }
    }
}
