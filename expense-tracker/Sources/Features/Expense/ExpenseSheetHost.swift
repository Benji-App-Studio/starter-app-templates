import SwiftData
import SwiftUI

/// Presents the expense sheet for a screen and owns what happens after it closes: the success
/// haptic on save, and the Undo line after a delete. Today and Report both use it, so deleting
/// behaves the same from either.
struct ExpenseSheetHost: ViewModifier {
    @Binding var sheet: ExpenseSheetItem?
    let defaultCategoryID: String
    let currency: String
    let onSaved: () -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var deleted: DeletedExpense?
    @State private var savedCount = 0
    @State private var restoredCount = 0
    @State private var notice: Notice?

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let deleted {
                    UndoDeleteBar(deleted: deleted, currency: currency, onUndo: undo, onExpire: expire)
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .background(Theme.paper)
                        .transition(reduceMotion ? .opacity : .opacity.combined(with: .offset(y: Theme.Spacing.xs)))
                }
            }
            .animation(Motion.step, value: deleted)
            .sheet(item: $sheet) { item in
                ExpenseSheet(item: item, defaultCategoryID: defaultCategoryID, onSaved: saved, onDeleted: showUndo)
            }
            .sensoryFeedback(.success, trigger: savedCount)
            .sensoryFeedback(.success, trigger: restoredCount)
            .noticeAlert($notice)
    }

    private func saved() {
        deleted = nil
        savedCount += 1
        onSaved()
    }

    private func showUndo(_ expense: DeletedExpense) {
        deleted = expense
        onSaved()
    }

    private func undo() {
        guard let expense = deleted else { return }
        do {
            try expense.restore(into: context)
            deleted = nil
            restoredCount += 1
            onSaved()
        } catch {
            notice = Notice(title: "Could not put it back", message: "\(expense.title) was not restored. Add it again from Add expense.")
        }
    }

    private func expire() {
        deleted = nil
    }
}

extension View {
    /// The expense sheet, its haptics and the Undo line for deletes. See `ExpenseSheetHost`.
    func expenseSheet(
        _ sheet: Binding<ExpenseSheetItem?>,
        defaultCategoryID: String,
        currency: String,
        onSaved: @escaping () -> Void = {}
    ) -> some View {
        modifier(ExpenseSheetHost(sheet: sheet, defaultCategoryID: defaultCategoryID, currency: currency, onSaved: onSaved))
    }
}
