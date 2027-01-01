import StoreKit
import SwiftData
import SwiftUI

/// Writes or changes an entry: the amount large at the top, then the envelope it comes out of, then
/// the details. The chosen envelope shows at once what will be left in it.
struct EntryEditor: View {
    let sheet: EntrySheet
    /// The page under the editor shows the envelopes, so a note may fly out of one after Save.
    var notesFly = false

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Account.order) private var accounts: [Account]
    @Query(sort: \Category.order) private var categories: [Category]
    @Query private var entries: [Entry]
    @Query private var moves: [EnvelopeMove]

    @State private var kind = EntryKind.expense
    @State private var amountText = ""
    @State private var category: Category?
    @State private var date = Date.now
    @State private var account: Account?
    @State private var toAccount: Account?
    @State private var repeatRule = RepeatRule.never
    @State private var paid = true
    @State private var note = ""
    @State private var picksCategory = false
    @State private var newAccount: AccountSlot?
    @State private var locked: PremiumFeature?
    @State private var confirmsDelete = false
    @State private var loaded = false
    /// The new entry once it is saved; the envelopes must not count it twice while the editor closes.
    @State private var written: Entry?
    @FocusState private var typing: Bool
    @FocusState private var writing: Bool

    private enum AccountSlot: Identifiable {
        case from, to
        var id: Self { self }
    }

    private var entry: Entry? { sheet.entry }
    private var amount: Double { Money.parse(amountText) ?? 0 }

    /// What is still missing, said under the amount, or nil when the entry can be saved.
    private var missing: String? {
        if amount <= 0 { return "Type an amount." }
        if account == nil { return "Choose an account." }
        if kind == .transfer {
            if accounts.count < 2 { return "A transfer needs two accounts. Add one below." }
            if toAccount == nil || toAccount?.id == account?.id { return "Choose two different accounts." }
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    KindSwitch(options: EntryKind.allCases, selection: $kind) { $0.title }
                    BigAmountField(label: "Amount", text: $amountText, focus: $typing)
                    if kind == .expense { strip }
                    details
                    if entry != nil {
                        QuietButton(title: "Delete this entry", color: Theme.over) { confirmsDelete = true }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .sheetBar(entry == nil ? "New entry" : "Change entry", canSave: missing == nil, save: save) { dismiss() }
            .sheet(isPresented: $picksCategory) {
                CategoryPicker(kind: kind == .income ? .income : .expense) { category = $0 }
            }
            .sheet(item: $newAccount) { slot in
                AccountEditor(account: nil) { new in
                    if slot == .from { account = new } else { toAccount = new }
                }
            }
            .pricePage($locked)
            .deleteEntryAlert(entry, isPresented: $confirmsDelete) { dismiss() }
        }
        .onAppear(perform: load)
        .onChange(of: kind) { _, new in settle(new) }
    }

    @ViewBuilder private var strip: some View {
        let period = Period.containing(date, frequency: model.frequency, rules: model.rules)
        let board = Board(categories: categories, entries: entries, moves: moves, period: period, rules: model.rules, options: model.boardOptions)
        if !board.envelopes.isEmpty {
            EnvelopeStrip(envelopes: board.envelopes, selection: $category, amount: amount, alreadySpent: spentBefore(in: period))
                .padding(.vertical, -Theme.Spacing.xs)
        }
    }

    private func spentBefore(in period: Period) -> (category: UUID, amount: Double)? {
        guard let entry = entry ?? written, entry.kind == .expense, let id = entry.category?.id, period.contains(entry.date) else { return nil }
        return (id, entry.amount)
    }

    private var details: some View {
        VStack(spacing: 0) {
            if kind != .transfer {
                Button { picksCategory = true } label: {
                    Row(title: "Category") {
                        HStack(spacing: Theme.Spacing.xs) {
                            if let category {
                                CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex, size: 24)
                            }
                            RowValue(text: category?.name ?? "None", symbol: "chevron.right")
                        }
                    }
                }
                .buttonStyle(PressStyle())
                RowRule()
            }
            accountRow(kind == .transfer ? "From" : "Account", slot: .from, selection: $account)
            RowRule()
            if kind == .transfer {
                accountRow("To", slot: .to, selection: $toAccount)
                RowRule()
            }
            Row(title: "Date") {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            RowRule()
            Menu {
                Picker("Repeats", selection: ruleChoice) {
                    ForEach(RepeatRule.allCases) { Text($0.title).tag($0) }
                }
            } label: {
                Row(title: "Repeats") {
                    HStack(spacing: Theme.Spacing.xs) {
                        if !model.entitled, !FreeTier.repeatingTransactions {
                            Image(systemName: "lock.fill").font(.caption).accessibilityLabel("Premium")
                        }
                        RowValue(text: repeatRule.title)
                    }
                }
            }
            RowRule()
            Toggle("Paid", isOn: $paid)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .tint(Theme.accent)
                .frame(minHeight: Theme.Size.row)
            RowRule()
            TextField("Note", text: $note, prompt: Text("Note").foregroundStyle(Theme.secondary), axis: .vertical)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .lineLimit(1...4)
                .focused($writing)
                .frame(minHeight: Theme.Size.row)
        }
        .rowsCard()
    }

    private func accountRow(_ title: String, slot: AccountSlot, selection: Binding<Account?>) -> some View {
        Menu {
            Picker(title, selection: selection) {
                ForEach(accounts) { Text($0.name).tag(Optional($0)) }
            }
            Button("New account", systemImage: "plus") {
                if model.canAddAccount(count: accounts.count) { newAccount = slot } else { locked = .accounts }
            }
        } label: {
            Row(title: title) { RowValue(text: selection.wrappedValue?.name ?? "Choose") }
        }
    }

    private var ruleChoice: Binding<RepeatRule> {
        Binding(get: { repeatRule }, set: { rule in
            if rule == .never || model.entitled || FreeTier.repeatingTransactions { repeatRule = rule } else { locked = .repeating }
        })
    }

    /// A category of the other kind does not stay; a transfer gets a second account.
    private func settle(_ kind: EntryKind) {
        if let category, category.kind != (kind == .income ? .income : .expense) { self.category = nil }
        if kind == .transfer, toAccount == nil || toAccount?.id == account?.id {
            toAccount = accounts.first { $0.id != account?.id }
        }
    }

    private var usualAccount: Account? {
        accounts.first { $0.id.uuidString == model.defaultAccountID } ?? accounts.first
    }

    private func startEmpty() {
        paid = model.paidByDefault
        account = usualAccount
        settle(kind)
        typing = true
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        switch sheet {
        case .edit(let entry):
            kind = entry.kind
            amountText = Money.editable(entry.amount, decimals: true)
            category = entry.category
            date = entry.date
            account = entry.account
            toAccount = entry.toAccount
            repeatRule = entry.repeatRule
            paid = entry.paid
            note = entry.note
        case .new(let kind, let category):
            self.kind = kind
            self.category = category
            startEmpty()
        case .transfer(let other):
            kind = .transfer
            // Into that account, unless it is the one that money usually leaves.
            if other.id != usualAccount?.id { toAccount = other }
            startEmpty()
        }
    }

    private func save() {
        guard missing == nil else { return }
        let saved: Entry
        if let entry {
            saved = entry
            LedgerStore.setRule(repeatRule, of: entry, in: context)
        } else {
            saved = Entry(kind: kind, amount: amount, date: date, category: nil, account: nil, repeatRule: repeatRule)
            context.insert(saved)
            written = saved
            model.savedCount += 1
        }
        saved.kind = kind
        saved.amount = amount
        saved.date = date
        saved.category = kind == .transfer ? nil : category
        saved.account = account
        saved.toAccount = kind == .transfer ? toAccount : nil
        saved.paid = paid
        saved.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if entry == nil { launchNote() }
        try? context.save()
        LedgerStore.catchUpRepeats(context, paidByDefault: model.paidByDefault)
        if entry == nil, model.savedCount == 3 { requestReview() }
        dismiss()
    }

    /// Tells the page under this sheet that a note left one of its envelopes.
    private func launchNote() {
        guard notesFly, kind == .expense, let category, category.limit != nil, model.period().contains(date) else { return }
        let flight = NoteFlight(categoryID: category.id)
        model.flight = flight
        Task {
            try? await Task.sleep(for: .seconds(2))
            if model.flight == flight { model.flight = nil }
        }
    }
}
