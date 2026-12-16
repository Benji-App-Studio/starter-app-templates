import SwiftData
import SwiftUI

/// BUDGET: the period length, a limit per category, ADD CATEGORY, the overall-bar switch, and the
/// overall amount (the sum of limits, or typed). Changes apply as they are made.
struct BudgetEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var manualText = ""
    @State private var showsFrequency = false
    @State private var adds = false

    private var budgeted: [Category] {
        categories.filter { $0.kind == .expense && $0.limit != nil }
    }

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Button { withAnimation(Motion.quick) { showsFrequency.toggle() } } label: {
                        FormRow(title: "Budget frequency") {
                            RowValue(text: model.frequency.title, isOpen: showsFrequency)
                        }
                    }
                    .buttonStyle(PressStyle())
                    if showsFrequency {
                        ChipRow {
                            ForEach(BudgetFrequency.allCases) { option in
                                Chip(title: option.title, isSelected: model.frequency == option) { model.frequency = option }
                            }
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                        HairlineRule()
                    }

                    if budgeted.isEmpty {
                        Text("You haven't added any categories yet. Tap the button below to add categories and set a spending limit for each.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .padding(.top, Theme.Spacing.lg)
                    } else {
                        HStack {
                            CaptionText("Category")
                            Spacer()
                            CaptionText("Amount")
                        }
                        .padding(.top, Theme.Spacing.xl)
                        .padding(.bottom, Theme.Spacing.xs)
                        ForEach(budgeted) { category in
                            LimitRow(category: category)
                        }
                    }

                    Button("Add category") { adds = true }
                        .buttonStyle(.outlineFilled)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.lg)
                    HairlineRule()

                    Toggle("Show overall budget bar", isOn: $model.showsOverallBar)
                        .frame(minHeight: Theme.Size.row)
                    Toggle("Calculate amount automatically", isOn: $model.autoBudget)
                        .frame(minHeight: Theme.Size.row)
                    FormRow(title: "Amount") {
                        if model.autoBudget {
                            Text(model.money(BudgetMath.base(categories: categories, auto: true, manual: 0)))
                                .font(Theme.Typeface.callout.monospacedDigit())
                                .padding(.horizontal, Theme.Spacing.sm)
                                .frame(minHeight: 36)
                                .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field - 2, style: .continuous))
                        } else {
                            AmountField(label: "Budget amount", text: $manualText, currency: model.currency)
                        }
                    }
                    Text(model.autoBudget ? "The total of your category limits, per \(model.frequency.title.lowercased())."
                         : "Your total budget per \(model.frequency.title.lowercased()), whatever the categories add up to.")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, Theme.Spacing.xs)
                }
                .font(Theme.Typeface.body)
                .tint(Theme.accent)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar("Budget") { dismiss() }
            .sheet(isPresented: $adds) {
                CategoryPicker(kind: .expense, excluding: Set(budgeted.map(\.id))) { category in
                    category.limit = 0
                }
            }
        }
        .onAppear(perform: load)
        .onChange(of: manualText) { _, text in model.manualBudget = Money.parse(text) ?? 0 }
        .onDisappear { try? context.save() }
    }

    private func load() {
        manualText = Money.editable(model.manualBudget, decimals: true)
    }
}
