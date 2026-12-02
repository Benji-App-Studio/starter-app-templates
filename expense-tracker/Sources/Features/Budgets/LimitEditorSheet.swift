import SwiftData
import SwiftUI

/// One category's monthly limit, typed on the same keypad as an expense.
struct LimitEditorSheet: View {
    let item: LimitEditorItem

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var amount: AmountInput
    @State private var confirmsRemove = false
    @State private var clearCount = 0

    init(item: LimitEditorItem) {
        self.item = item
        _amount = State(initialValue: AmountInput(cents: item.monthlyLimitCents))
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
                        TypedAmount(amount: amount, currency: model.currency)
                        Text("\(Money.format(item.spentCents, currency: model.currency)) spent so far this month")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Keypad(onKey: { amount.apply($0) }, onClear: clear)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Save limit", isEnabled: amount.cents > 0) { commit(amount.cents) }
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
                                Button("Remove", role: .destructive) { commit(0) }
                            } message: {
                                Text("Spending still counts toward the month.")
                            }
                    }
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.raised)
        .sensoryFeedback(.impact(weight: .medium), trigger: clearCount)
    }

    private func clear() {
        guard !amount.isEmpty else { return }
        amount.clear()
        clearCount += 1
    }

    private func commit(_ cents: Int) {
        LedgerStore.setLimit(cents, for: item.category.id, in: context)
        dismiss()
    }
}
