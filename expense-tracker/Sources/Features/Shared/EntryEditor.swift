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
    @State private var picksDate = false
    @FocusState private var amountFocused: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var amountSize = Theme.Size.entryAmount

    private enum OpenRow { case account, fromAccount, toAccount, repeating }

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

                    if kind != .transfer {
                        categoryRow
                    }
                    dateRow
                    if kind == .transfer {
                        accountRow(title: "From account", row: .fromAccount, selection: $account)
                        accountRow(title: "To account", row: .toAccount, selection: $toAccount)
                    } else {
                        accountRow(title: "Account", row: .account, selection: $account)
                    }
                    repeatRow
                    paidRow
                    TextField("Notes", text: $note, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1...4)
                        .frame(minHeight: Theme.Size.row)

                    if entry != nil {
                        Button("Delete", role: .destructive) { confirmsDelete = true }
                            .buttonStyle(.outline)
                            .padding(.top, Theme.Spacing.xxl)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar(entry == nil ? "New transaction" : "Edit transaction", canSave: canSave, save: save) { dismiss() }
            .sheet(isPresented: $picksCategory) {
                CategoryPicker(kind: kind == .income ? .income : .expense) { category = $0 }
            }
            .sheet(isPresented: $addsAccount) {
                AccountEditor(account: nil) { account = $0 }
            }
            .sheet(isPresented: $showsPaywall) {
                PaywallView { showsPaywall = false }
            }
            .alert("Delete this transaction?", isPresented: $confirmsDelete) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text(entry?.seriesID == nil ? "This can't be undone." : "Only this occurrence is deleted. Earlier ones stay, and the series stops repeating.")
            }
        }
        .onAppear(perform: load)
        .sensoryFeedback(.selection, trigger: kind) { _, _ in model.haptics }
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new && model.haptics }
    }

    private var amountPrompt: String { model.decimals ? "0.00" : "0" }

    private var amountInput: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text(Money.symbol(model.currency))
                .font(.system(size: amountSize * 0.7, weight: .light))
                .foregroundStyle(Theme.secondary)
            // A hidden copy of the text sizes the field, so the symbol hugs whatever is typed
            // instead of keeping the prompt's width.
            Text(amountText.isEmpty ? amountPrompt : amountText)
                .font(.system(size: amountSize, weight: .regular).monospacedDigit())
                .hidden()
                .overlay {
                    TextField("Amount", text: $amountText, prompt: Text(amountPrompt).foregroundStyle(Theme.muted))
                        .font(.system(size: amountSize, weight: .regular).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .keyboardType(model.decimals ? .decimalPad : .numberPad)
                        .focused($amountFocused)
                        .multilineTextAlignment(.center)
                }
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

    /// Date opens the system calendar in a floating card over the form, not a sheet.
    private var dateRow: some View {
        Button {
            amountFocused = false
            picksDate = true
        } label: {
            FormRow(title: "Date") {
                RowValue(text: date.formatted(.dateTime.month(.abbreviated).day().year()))
            }
        }
        .buttonStyle(PressStyle())
        .popover(isPresented: $picksDate, arrowEdge: .top) {
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(Theme.accent)
                .padding(Theme.Spacing.sm)
                .frame(width: 320)
                .presentationCompactAdaptation(.popover)
        }
        .onChange(of: date) { picksDate = false }
    }

    /// An account row shows the chosen account and opens to a row of chips, with New at the end.
    private func accountRow(title: String, row: OpenRow, selection: Binding<Account?>) -> some View {
        VStack(spacing: 0) {
            Button { toggle(row) } label: {
                FormRow(title: title) {
                    RowValue(text: selection.wrappedValue?.name ?? "Choose", isOpen: open == row,
                             isPlaceholder: selection.wrappedValue == nil)
                }
            }
            .buttonStyle(PressStyle())
            if open == row {
                ChipRow {
                    ForEach(accounts) { option in
                        Chip(title: option.name, isSelected: selection.wrappedValue?.id == option.id) {
                            selection.wrappedValue = option
                            withAnimation(Motion.quick) { open = nil }
                        }
                    }
                    Chip(title: "New", symbol: "plus", isSelected: false, action: newAccount)
                }
                .padding(.vertical, Theme.Spacing.sm)
                HairlineRule()
            }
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
                HairlineRule()
            }
        }
    }

    private var paidRow: some View {
        Button { paid.toggle() } label: {
            FormRow(title: "Paid") {
                CheckCircle(isOn: paid, color: Theme.ink.opacity(0.7))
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
