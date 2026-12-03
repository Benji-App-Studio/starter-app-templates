import StoreKit
import SwiftData
import SwiftUI

/// New and Edit Transaction: kind pills, the amount large in the middle, then Category, Date, Account
/// (or From/To for a transfer), Repeating, Paid and Notes. Editing adds Delete.
struct EntryEditor: View {
    let entry: Entry?
    let initialKind: EntryKind

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \Account.order) private var accounts: [Account]

    @State private var kind = EntryKind.expense
    @State private var amountText = ""
    @State private var category: Category?
    @State private var date = Date.now
    @State private var account: Account?
    @State private var toAccount: Account?
    @State private var repeatRule = RepeatRule.never
    @State private var paid = true
    @State private var note = ""
    @State private var open: OpenRow?
    @State private var picksCategory = false
    @State private var addsAccount = false
    @State private var showsPaywall = false
    @State private var confirmsDelete = false
    @State private var loaded = false
    @FocusState private var amountFocused: Bool

    private enum OpenRow { case date, repeating }

    private var amount: Double { Money.parse(amountText) ?? 0 }

    private var canSave: Bool {
        guard amount > 0, account != nil else { return false }
        if kind == .transfer { return toAccount != nil && toAccount?.id != account?.id }
        return category != nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(EntryKind.allCases) { option in
                            KindPill(kind: option, isSelected: kind == option) { select(option) }
                        }
                    }
                    .padding(.top, Theme.Spacing.xs)

                    amountInput
                        .padding(.vertical, Theme.Spacing.xl)

                    if kind == .transfer {
                        accountChoice(title: "From", selection: $account)
                        accountChoice(title: "To", selection: $toAccount)
                    } else {
                        categoryRow
                    }
                    dateRow
                    if kind != .transfer {
                        accountChoice(title: "Account", selection: $account)
                    }
                    repeatRow
                    paidRow
                    TextField("Notes", text: $note, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1...4)
                        .frame(minHeight: Theme.Size.row)

                    if entry != nil {
                        Button("Delete transaction", role: .destructive) { confirmsDelete = true }
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.over)
                            .frame(minHeight: Theme.Size.hit)
                            .padding(.top, Theme.Spacing.xl)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar(entry == nil ? "New transaction" : "Edit transaction") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
            .sheet(isPresented: $picksCategory) {
                CategoryPicker(kind: kind == .income ? .income : .expense) { category = $0 }
            }
            .sheet(isPresented: $addsAccount) {
                AccountEditor(account: nil) { account = $0 }
            }
            .sheet(isPresented: $showsPaywall) {
                PaywallView { showsPaywall = false }
            }
            .confirmationDialog("Delete this transaction?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text(entry?.seriesID == nil ? "This can't be undone." : "Only this occurrence is deleted. Earlier ones stay, and the series stops repeating.")
            }
        }
        .onAppear(perform: load)
        .sensoryFeedback(.selection, trigger: kind) { _, _ in model.haptics }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new && model.haptics }
    }

    private var amountInput: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text(Money.symbol(model.currency))
                .font(Theme.Typeface.numeralMedium)
                .foregroundStyle(Theme.secondary)
            TextField("Amount", text: $amountText, prompt: Text("0").foregroundStyle(Theme.muted))
                .font(Theme.Typeface.numeral)
                .foregroundStyle(Theme.ink)
                .keyboardType(model.decimals ? .decimalPad : .numberPad)
                .focused($amountFocused)
                .fixedSize()
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
        .onTapGesture { amountFocused = true }
    }

    private var categoryRow: some View {
        Button { picksCategory = true } label: {
            FormRow(title: "Category") {
                HStack(spacing: Theme.Spacing.xs) {
                    if let category {
                        CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex, size: 24)
                    }
                    RowValue(text: category?.name ?? "Choose", isPlaceholder: category == nil)
                }
            }
        }
        .buttonStyle(PressStyle())
    }

    private var dateRow: some View {
        VStack(spacing: 0) {
            Button { toggle(.date) } label: {
                FormRow(title: "Date") {
                    RowValue(text: date.formatted(date: .abbreviated, time: .omitted), isOpen: open == .date)
                }
            }
            .buttonStyle(PressStyle())
            if open == .date {
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                DashedRule()
            }
        }
    }

    private func accountChoice(title: String, selection: Binding<Account?>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(selection.wrappedValue?.name ?? "Choose")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(selection.wrappedValue == nil ? Theme.accent : Theme.secondary)
            }
            .frame(minHeight: Theme.Size.row)
            ChipRow {
                ForEach(accounts) { option in
                    Chip(title: option.name, isSelected: selection.wrappedValue?.id == option.id) {
                        selection.wrappedValue = option
                    }
                }
                Chip(title: "New", symbol: "plus", isSelected: false, action: newAccount)
            }
            .padding(.bottom, Theme.Spacing.sm)
            DashedRule()
        }
    }

    private var repeatRow: some View {
        VStack(spacing: 0) {
            Button { toggle(.repeating) } label: {
                FormRow(title: "Repeating") {
                    RowValue(text: repeatRule == .never ? "No" : repeatRule.title, isOpen: open == .repeating)
                }
            }
            .buttonStyle(PressStyle())
            if open == .repeating {
                ChipRow {
                    ForEach(RepeatRule.allCases) { rule in
                        Chip(title: rule.title, isSelected: repeatRule == rule) { chooseRepeat(rule) }
                    }
                }
                .padding(.vertical, Theme.Spacing.sm)
                DashedRule()
            }
        }
    }

    private var paidRow: some View {
        Button { paid.toggle() } label: {
            FormRow(title: "Paid") {
                CheckCircle(isOn: paid, color: Theme.positive)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityValue(paid ? "Paid" : "Not paid")
    }

    private func select(_ option: EntryKind) {
        guard option != kind else { return }
        kind = option
        if let category, category.kind != (option == .income ? .income : .expense) {
            self.category = nil
        }
        if option == .transfer, toAccount == nil {
            toAccount = accounts.first { $0.id != account?.id }
        }
    }

    private func toggle(_ row: OpenRow) {
        amountFocused = false
        withAnimation(Motion.quick) { open = open == row ? nil : row }
    }

    private func chooseRepeat(_ rule: RepeatRule) {
        if rule != .never, !model.entitled, !FreeTier.repeatingTransactions {
            showsPaywall = true
            return
        }
        repeatRule = rule
    }

    private func newAccount() {
        if accounts.count >= FreeTier.accountLimit, !model.entitled {
            showsPaywall = true
        } else {
            addsAccount = true
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let entry {
            kind = entry.kind
            amountText = Money.editable(entry.amount, decimals: true)
            category = entry.category
            date = entry.date
            account = entry.account
            toAccount = entry.toAccount
            repeatRule = entry.repeatRule
            paid = entry.paid
            note = entry.note
        } else {
            kind = initialKind
            paid = model.paidByDefault
            account = accounts.first { $0.id.uuidString == model.defaultAccountID } ?? accounts.first
            if kind == .transfer { toAccount = accounts.first { $0.id != account?.id } }
            amountFocused = true
        }
    }

    private func save() {
        let target: Entry
        if let entry {
            target = entry
            if entry.repeatRule != .never, repeatRule == .never {
                LedgerStore.stopRepeating(entry, in: context)
            } else if entry.seriesID == nil, repeatRule != .never {
                entry.seriesID = UUID()
            }
        } else {
            target = Entry(kind: kind, amount: amount, date: date, category: nil, account: nil, repeatRule: repeatRule)
            context.insert(target)
            model.savedCount += 1
        }
        target.kind = kind
        target.amount = amount
        target.date = date
        target.category = kind == .transfer ? nil : category
        target.account = account
        target.toAccount = kind == .transfer ? toAccount : nil
        target.repeatRule = repeatRule
        target.paid = paid
        target.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        try? context.save()
        LedgerStore.catchUpRepeats(context, paidByDefault: model.paidByDefault)
        if entry == nil, model.savedCount == 3 { requestReview() }
        model.loggedTick += 1
        dismiss()
    }

    private func delete() {
        if let entry {
            LedgerStore.stopRepeating(entry, in: context)
            context.delete(entry)
            try? context.save()
        }
        dismiss()
    }
}
