import SwiftData
import SwiftUI

/// Every envelope and what goes into it, for how long it has to last, and where the money comes from.
/// Changes are kept as they are made.
struct FillSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var drafts: [FillDraft] = []
    @State private var loaded = false
    @State private var picks = false
    @State private var poolText = ""
    @FocusState private var typingPool: Bool

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    FillBoard(drafts: $drafts, pool: model.boardOptions.pool, remove: remove)
                    WashButton(title: "Add an envelope", symbol: "plus") { picks = true }
                        .padding(.top, -Theme.Spacing.sm)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        GroupTitle("How long they last")
                        FlowLayout(spacing: Theme.Spacing.xs) {
                            ForEach(BudgetFrequency.allCases) { option in
                                Chip(title: option.title, isSelected: model.frequency == option) { model.frequency = option }
                            }
                        }
                        Text("Then every envelope is filled again. The first day is in Settings.")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        GroupTitle("The money")
                        VStack(spacing: 0) {
                            Toggle("I have a fixed sum", isOn: fixed)
                                .frame(minHeight: Theme.Size.row)
                            if !model.autoBudget {
                                RowRule()
                                HStack {
                                    Text("Sum \(model.frequency.each)")
                                    Spacer(minLength: Theme.Spacing.xs)
                                    AmountField(label: "Sum", text: $poolText, focus: $typingPool)
                                }
                                .frame(minHeight: Theme.Size.row)
                            }
                        }
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .rowsCard()
                        Text(model.autoBudget ? "Your budget is what the envelopes hold together."
                             : "You fill the envelopes from this sum, and you see what is not in one yet.")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.immediately)
            .sheetBar("Envelopes") { dismiss() }
            .sheet(isPresented: $picks) {
                CategoryPicker(kind: .expense, title: "Add an envelope", excluding: Set(drafts.map(\.id))) { category in
                    withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { drafts.append(FillDraft(category, amount: 0)) }
                }
            }
        }
        .onAppear(perform: load)
        .onChange(of: drafts) { save() }
        .onChange(of: poolText) { _, new in
            guard typingPool else { return }
            model.manualBudget = Money.parse(new) ?? 0
        }
        .onDisappear { if model.manualBudget <= 0 { model.autoBudget = true } }
    }

    private var fixed: Binding<Bool> {
        Binding(get: { !model.autoBudget }, set: { isOn in
            withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { model.autoBudget = !isOn }
            guard isOn else { return }
            // Start from what the envelopes hold, so nothing is wrong before the sum is typed.
            if model.manualBudget <= 0 { model.manualBudget = drafts.reduce(0) { $0 + $1.amount } }
            poolText = Money.editable(model.manualBudget, decimals: true)
            typingPool = true
        })
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        drafts = categories.filter { $0.kind == .expense && $0.limit != nil }.map { FillDraft($0, amount: $0.limit ?? 0) }
        poolText = Money.editable(model.manualBudget, decimals: true)
    }

    private func save() {
        for category in categories where category.kind == .expense {
            let amount = drafts.first { $0.id == category.id }?.amount
            if category.limit != amount { category.limit = amount }
        }
        try? context.save()
    }

    private func remove(_ draft: FillDraft) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { drafts.removeAll { $0.id == draft.id } }
    }
}
