import SwiftData
import SwiftUI

/// New and Edit Account: the name, a type from DAILY SPENDING, SAVINGS or DEBT, the starting balance
/// (or amount owed) and an optional goal. Editing adds Delete, except for the last account.
struct AccountEditor: View {
    let account: Account?
    var saved: (Account) -> Void = { _ in }

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Account.order) private var accounts: [Account]
    @State private var name = ""
    @State private var type = AccountType.checking
    @State private var balanceText = ""
    @State private var goalText = ""
    @State private var confirmsDelete = false
    @State private var loaded = false

    private var isDebt: Bool { type.group == .debt }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    TextField("Account name", text: $name)
                        .font(Theme.Typeface.title3)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.button)
                        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))

                    ForEach(AccountGroup.allCases) { group in
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            CaptionText(group.title)
                            FlowLayout(spacing: Theme.Spacing.xs) {
                                ForEach(AccountType.types(in: group)) { option in
                                    Chip(title: option.title, symbol: option.symbol, isSelected: type == option) {
                                        choose(option)
                                    }
                                }
                            }
                        }
                    }

                    VStack(spacing: 0) {
                        FormRow(title: isDebt ? "Amount owed" : "Starting balance") {
                            AmountField(label: isDebt ? "Amount owed" : "Starting balance", text: $balanceText, currency: model.currency)
                        }
                        if type.group != .spending {
                            FormRow(title: isDebt ? "Original amount" : "Savings goal") {
                                AmountField(label: isDebt ? "Original amount" : "Savings goal", text: $goalText, currency: model.currency)
                            }
                        }
                    }
                    Text(isDebt ? "Transfers into a debt account pay it down. The bar shows how much of the original amount is paid off."
                         : type.group == .savings ? "Transfers into this account count toward the goal." : "Expenses and income you log here move this balance.")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)

                    if let account, accounts.count > 1 {
                        Button("Delete account", role: .destructive) { confirmsDelete = true }
                            .foregroundStyle(Theme.over)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                            .confirmationDialog("Delete \(account.name)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                                Button("Delete", role: .destructive, action: delete)
                            } message: {
                                Text("Its transactions are deleted too. This can't be undone.")
                            }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar(account == nil ? "New account" : "Edit account") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .onAppear(perform: load)
    }

    private func choose(_ option: AccountType) {
        let wasDefaultName = name.isEmpty || name == type.title
        type = option
        if wasDefaultName { name = option.title }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let account {
            name = account.name
            type = account.type
            balanceText = Money.editable(abs(account.openingBalance), decimals: true)
            goalText = Money.editable(account.goal, decimals: true)
        }
    }

    private func save() {
        let typed = Money.parse(balanceText) ?? 0
        let opening = isDebt ? -abs(typed) : typed
        let goal = type.group == .spending ? nil : Money.parse(goalText)
        let target: Account
        if let account {
            target = account
        } else {
            target = Account(name: "", type: type, openingBalance: 0, order: (accounts.map(\.order).max() ?? 0) + 1)
            context.insert(target)
        }
        target.name = name.trimmingCharacters(in: .whitespaces)
        target.type = type
        target.openingBalance = opening
        target.goal = goal
        try? context.save()
        saved(target)
        dismiss()
    }

    private func delete() {
        if let account {
            if model.defaultAccountID == account.id.uuidString { model.defaultAccountID = nil }
            context.delete(account)
            try? context.save()
        }
        dismiss()
    }
}
