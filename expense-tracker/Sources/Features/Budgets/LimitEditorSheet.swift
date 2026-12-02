import SwiftData
import SwiftUI

/// One category's monthly limit, typed on the same keypad as an expense.
struct LimitEditorSheet: View {
    let item: LimitEditorItem
    let onSaved: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var entry: AmountEntry
    @State private var confirmsRemove = false
    @State private var notice: Notice?

    init(item: LimitEditorItem, onSaved: @escaping () -> Void) {
        self.item = item
        self.onSaved = onSaved
        _entry = State(initialValue: AmountEntry(cents: item.monthlyLimitCents))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: item.category.symbol)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.secondary)
                            .accessibilityHidden(true)
                        Text("Monthly limit")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        TypedAmount(amount: entry.amount, currency: model.currency)
                        KeypadMessage(refusal: entry.refusal, count: entry.refusalCount, currency: model.currency)
                        Text("\(Money.format(item.spentCents, currency: model.currency)) spent so far this month")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Keypad(onKey: press, onClear: clear)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Save limit", isEnabled: entry.cents > 0, action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.raised)
            }
            .background(Theme.raised)
            .navigationTitle(item.category.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark", role: .cancel) { dismiss() }
                }
                if item.monthlyLimitCents > 0 {
                    ToolbarItem(placement: .destructiveAction) {
                        Button("Remove limit", systemImage: "trash", role: .destructive) { confirmsRemove = true }
                            .tint(Theme.over)
                            .confirmationDialog("Remove the \(item.category.label) limit?", isPresented: $confirmsRemove, titleVisibility: .visible) {
                                Button("Remove", role: .destructive, action: remove)
                            } message: {
                                Text("Spending still counts toward the month.")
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
        commit(entry.cents)
    }

    private func remove() {
        commit(0)
    }

    private func commit(_ cents: Int) {
        do {
            try LedgerStore.setLimit(cents, for: item.category.id, in: context)
            onSaved()
            dismiss()
        } catch {
            notice = Notice(title: "Could not save the limit", message: "The \(item.category.label) limit is unchanged. Try again.")
        }
    }
}
