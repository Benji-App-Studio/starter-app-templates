import SwiftData
import SwiftUI

/// The add and edit sheet, and the one raised object in the app: the amount on the in-app keypad,
/// the category strip, a note and the day. Saving sends the Today number counting down.
struct ExpenseSheet: View {
    let expense: Expense?
    let onSaved: () -> Void
    /// Copied from the sheet item: after a delete the sheet may be rebuilt while it closes, and a
    /// deleted model must not be read.
    private let isEditing: Bool
    private let originalDate: Date?

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var amount: AmountInput
    @State private var categoryID: String
    @State private var note: String
    @State private var spentAt: Date
    @State private var confirmsDelete = false
    @State private var clearCount = 0
    @State private var notice: Notice?

    private static let noteLimit = 60

    init(item: ExpenseSheetItem, defaultCategoryID: String, onSaved: @escaping () -> Void) {
        expense = item.expense
        self.onSaved = onSaved
        isEditing = item.expense != nil
        originalDate = item.spentAt
        _amount = State(initialValue: AmountInput(cents: item.amountCents))
        _categoryID = State(initialValue: item.categoryID ?? defaultCategoryID)
        _note = State(initialValue: item.note)
        _spentAt = State(initialValue: item.spentAt ?? .now)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    TypedAmount(amount: amount, currency: model.currency)
                        .padding(.horizontal, Theme.Spacing.gutter)
                    CategoryStrip(selection: $categoryID)
                    NoteAndDay(note: $note, spentAt: $spentAt, existing: originalDate)
                        .padding(.horizontal, Theme.Spacing.gutter)
                    Keypad(onKey: press, onClear: clear)
                        .padding(.horizontal, Theme.Spacing.gutter)
                }
                .padding(.top, Theme.Spacing.xs)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: isEditing ? "Save changes" : "Add expense", isEnabled: amount.cents > 0, action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.raised)
            }
            .background(Theme.raised)
            .navigationTitle(isEditing ? "Edit expense" : "New expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .cancel) { dismiss() }
                }
                if isEditing {
                    ToolbarItem(placement: .destructiveAction) {
                        Button("Delete expense", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                            .tint(Theme.over)
                            .confirmationDialog("Delete this expense?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                                Button("Delete", role: .destructive, action: delete)
                            } message: {
                                Text("It is removed from this month's total.")
                            }
                    }
                }
            }
            .onChange(of: note) { _, new in
                if new.count > Self.noteLimit { note = String(new.prefix(Self.noteLimit)) }
            }
            .noticeAlert($notice)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.raised)
        .sensoryFeedback(.impact(weight: .medium), trigger: clearCount)
    }

    private func press(_ key: KeypadKey) {
        amount.apply(key)
    }

    private func clear() {
        guard !amount.isEmpty else { return }
        amount.clear()
        clearCount += 1
    }

    private func save() {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if let expense {
            expense.amountCents = amount.cents
            expense.categoryID = categoryID
            expense.note = trimmed
            expense.spentAt = spentAt
        } else {
            context.insert(Expense(amountCents: amount.cents, categoryID: categoryID, note: trimmed, spentAt: spentAt))
        }
        do {
            try context.save()
            onSaved()
            dismiss()
        } catch {
            notice = Notice(title: "Could not save", message: "The expense was not saved. Try again.")
        }
    }

    private func delete() {
        guard let expense else { return }
        context.delete(expense)
        try? context.save()
        dismiss()
    }
}
