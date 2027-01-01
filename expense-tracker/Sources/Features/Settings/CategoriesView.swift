import SwiftData
import SwiftUI

/// Every category. A tap changes one; touch and hold moves it to another place, and the envelopes on
/// the first page lie in the same order.
struct CategoriesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var editing: Category?
    @State private var creating: CategoryKind?

    var body: some View {
        List {
            ForEach(CategoryKind.allCases) { kind in
                Section {
                    ForEach(categories.filter { $0.kind == kind }) { category in
                        Button { editing = category } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex)
                                Text(category.name)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                Spacer(minLength: Theme.Spacing.xs)
                                Chevron()
                            }
                            .frame(minHeight: 44)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                    }
                    .onMove { move(kind: kind, from: $0, to: $1) }
                    Button { creating = kind } label: {
                        Label("New category", systemImage: "plus")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.accentInk)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                } header: {
                    GroupTitle(kind == .expense ? "Money out" : "Money in")
                        .textCase(nil)
                        .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Theme.Spacing.xs, trailing: 0))
                } footer: {
                    if kind == .expense {
                        Text("Touch and hold a category to move it. The envelopes lie in this order.")
                            .font(Theme.Typeface.footnote)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .listRowBackground(Theme.card)
                .listRowSeparatorTint(Theme.rule)
            }
        }
        .listStyle(.insetGrouped)
        .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .scrollEdgeEffectStyle(.soft, for: .top)
        .toolbar { ToolbarItem(placement: .principal) { BarTitle("Categories") } }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
        .sheet(item: $editing) { CategoryEditor(category: $0, kind: $0.kind) }
        .sheet(item: $creating) { CategoryEditor(category: nil, kind: $0) }
    }

    private func move(kind: CategoryKind, from source: IndexSet, to destination: Int) {
        var rows = categories.filter { $0.kind == kind }
        rows.move(fromOffsets: source, toOffset: destination)
        let others = categories.filter { $0.kind != kind }
        for (index, category) in (kind == .expense ? rows + others : others + rows).enumerated() {
            category.order = index
        }
        try? context.save()
    }
}
