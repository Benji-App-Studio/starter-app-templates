import SwiftData
import SwiftUI

/// A new account or an old one: the name, what it is for, its type, what is in it, and for savings
/// and debt the sum it goes to.
struct AccountEditor: View {
    let account: Account?
    var saved: (Account) -> Void = { _ in }
    var deleted: () -> Void = {}

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Account.order) private var accounts: [Account]
    @State private var name = ""
    @State private var group = AccountGroup.spending
    @State private var type = AccountType.checking
    @State private var balanceText = ""
    /// A spending account can start below zero, such as an overdraft.
    @State private var isOwed = false
    @State private var goalText = ""
    @State private var confirmsDelete = false
    @State private var loaded = false

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    KindSwitch(options: AccountGroup.allCases, selection: $group) { $0.title }
                    VStack(spacing: 0) {
                        TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(Theme.secondary))
                            .submitLabel(.done)
                            .frame(minHeight: Theme.Size.row)
                        RowRule()
                        Menu {
                            Picker("Type", selection: $type) {
                                ForEach(AccountType.types(in: group)) { Label($0.title, systemImage: $0.symbol).tag($0) }
                            }
                        } label: {
                            Row(title: "Type") { RowValue(text: type.title) }
                        }
                        RowRule()
                        Row(title: group == .debt ? "You owed at the start" : "In it at the start") {
                            AmountField(label: "Starting balance", text: $balanceText)
                        }
                        if group == .spending {
                            RowRule()
                            Toggle("This is below zero", isOn: $isOwed)
                                .tint(Theme.accent)
                                .frame(minHeight: Theme.Size.row)
                        } else {
                            RowRule()
                            Row(title: group == .debt ? "The whole loan was" : "Goal") {
                                AmountField(label: group == .debt ? "The whole loan" : "Goal", text: $goalText)
                            }
                        }
                    }
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .rowsCard()
                    Text(hint)
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, -Theme.Spacing.sm)
                    if account != nil, accounts.count > 1 {
                        QuietButton(title: "Delete this account", color: Theme.over) { confirmsDelete = true }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.immediately)
            .sheetBar(account == nil ? "New account" : "Change account", canSave: !trimmed.isEmpty, save: save) { dismiss() }
            .alert("Delete \(account?.name ?? "this account")?", isPresented: $confirmsDelete, presenting: account) { account in
                Button("Delete", role: .destructive) { delete(account) }
                Button("Cancel", role: .cancel) {}
            } message: { account in
                Text(account.entries.isEmpty ? "You cannot get it back."
                     : account.entries.count == 1 ? "Its entry is deleted too. You cannot get them back."
                     : "Its \(account.entries.count) entries are deleted too. You cannot get them back.")
            }
            .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new && model.haptics }
        }
        .onAppear(perform: load)
        .onChange(of: group) { _, new in
            if type.group != new { choose(AccountType.types(in: new).first ?? .checking) }
        }
        .onChange(of: type) { old, new in
            if trimmed.isEmpty || name == old.title { name = new.title }
        }
    }

    private var hint: String {
        switch group {
        case .spending: "What you spend and earn here moves this balance."
        case .savings: "Transfers into this account fill its envelope."
        case .debt: "Transfers into this account pay it down."
        }
    }

    private func choose(_ option: AccountType) { type = option }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let account else { return }
        name = account.name
        type = account.type
        group = account.type.group
        isOwed = account.openingBalance < 0 && group == .spending
        balanceText = Money.editable(abs(account.openingBalance), decimals: true)
        goalText = Money.editable(account.goal, decimals: true)
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        let typed = Money.parse(balanceText) ?? 0
        let target: Account
        if let account {
            target = account
        } else {
            target = Account(name: "", type: type, openingBalance: 0, order: (accounts.map(\.order).max() ?? 0) + 1)
            context.insert(target)
        }
        target.name = trimmed
        target.type = type
        target.openingBalance = group == .debt || (group == .spending && isOwed) ? -typed : typed
        target.goal = group == .spending ? nil : Money.parse(goalText)
        try? context.save()
        saved(target)
        dismiss()
    }

    private func delete(_ account: Account) {
        if model.defaultAccountID == account.id.uuidString { model.defaultAccountID = nil }
        dismiss()
        deleted()
        context.delete(account)
        try? context.save()
    }
}
