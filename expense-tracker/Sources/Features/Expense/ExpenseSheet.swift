import SwiftData
import SwiftUI

/// The add and edit sheet, and the one raised object in the app: the amount on the in-app keypad,
/// the category strip, a note and the day. Saving sends the Today number counting down; deleting
/// hands a copy of the expense back so the screen underneath can offer Undo.
struct ExpenseSheet: View {
    let expense: Expense?
    let onSaved: () -> Void
    let onDeleted: (DeletedExpense) -> Void
    /// Copied from the sheet item: after a delete the sheet may be rebuilt while it closes, and a
    /// deleted model must not be read.
    private let item: ExpenseSheetItem
    private let isEditing: Bool
    private let originalDate: Date?

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var entry: AmountEntry
    @State private var categoryID: String
    @State private var note: String
    @State private var spentAt: Date
    @State private var confirmsDelete = false
    @State private var notice: Notice?
    @FocusState private var noteFocused: Bool

    private static let noteID = "note"

    init(item: ExpenseSheetItem, defaultCategoryID: String, onSaved: @escaping () -> Void, onDeleted: @escaping (DeletedExpense) -> Void) {
        self.item = item
        expense = item.expense
        self.onSaved = onSaved
        self.onDeleted = onDeleted
        isEditing = item.expense != nil
        originalDate = item.spentAt
        _entry = State(initialValue: AmountEntry(cents: item.amountCents))
        _categoryID = State(initialValue: item.categoryID ?? defaultCategoryID)
        _note = State(initialValue: item.note)
        _spentAt = State(initialValue: item.spentAt ?? .now)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Spacing.md) {
                        VStack(spacing: Theme.Spacing.xxs) {
                            TypedAmount(amount: entry.amount, currency: model.currency)
                            KeypadMessage(refusal: entry.refusal, count: entry.refusalCount, currency: model.currency)
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        CategoryStrip(selection: $categoryID)
                        NoteAndDay(note: $note, spentAt: $spentAt, existing: originalDate, isNoteFocused: $noteFocused)
                            .padding(.horizontal, Theme.Spacing.gutter)
                            .id(Self.noteID)
                        Keypad(onKey: press, onClear: clear)
                            .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    .padding(.top, Theme.Spacing.xs)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: noteFocused) { _, focused in
                    // Keep the note just above the keyboard, so the amount and the category strip
                    // above it stay in view while typing.
                    guard focused else { return }
                    withAnimation(reduceMotion ? nil : Motion.step) { proxy.scrollTo(Self.noteID, anchor: .bottom) }
                }
            }
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: isEditing ? "Save changes" : "Add expense", isEnabled: entry.cents > 0, action: save)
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
                                Text("It is removed from this month's total. You can undo it for a few seconds.")
                            }
                    }
                }
            }
            .noticeAlert($notice)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.raised)
        .sensoryFeedback(.impact(weight: .medium), trigger: entry.clearCount)
        .sensoryFeedback(.warning, trigger: entry.refusalCount)
    }

    private func press(_ key: KeypadKey) {
        entry.press(key)
    }

    private func clear() {
        entry.clear()
    }

    private func save() {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if let expense {
            expense.amountCents = entry.cents
            expense.categoryID = categoryID
            expense.note = trimmed
            expense.spentAt = spentAt
        } else {
            context.insert(Expense(amountCents: entry.cents, categoryID: categoryID, note: trimmed, spentAt: spentAt))
        }
        do {
            try context.save()
            onSaved()
            dismiss()
        } catch {
            context.rollback()
            notice = Notice(title: "Could not save", message: "Nothing was changed. Try again, and if it keeps failing, close and reopen the app.")
        }
    }

    private func delete() {
        guard let expense else { return }
        // Copied from the item the sheet opened on, before the model is gone.
        let copy = DeletedExpense(item: item)
        context.delete(expense)
        do {
            try context.save()
            onDeleted(copy)
            dismiss()
        } catch {
            context.rollback()
            notice = Notice(title: "Could not delete", message: "The expense is still in this month. Try again.")
        }
    }
}
