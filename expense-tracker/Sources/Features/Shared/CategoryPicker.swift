import SwiftData
import SwiftUI

/// Every category of a kind on one card, with a search field, and a way to make a new one.
struct CategoryPicker: View {
    let kind: CategoryKind
    var title = "Category"
    var excluding: Set<UUID> = []
    let pick: (Category) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var query = ""
    @State private var creates = false

    private var shown: [Category] {
        categories.filter { category in
            category.kind == kind && !excluding.contains(category.id)
                && (query.isEmpty || category.name.localizedStandardContains(query))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    SearchField(prompt: "Search", text: $query)
                    if shown.isEmpty {
                        Text(query.isEmpty ? "Every category has an envelope already. Make a new one below." : "There is no category with “\(query)” in its name.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .card()
                    } else {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: typeSize.isAccessibilitySize ? 2 : 3),
                                  spacing: Theme.Spacing.xs) {
                            ForEach(shown) { category in
                                Button { choose(category) } label: { cell(category) }
                                    .buttonStyle(PressStyle())
                            }
                        }
                        .card(padding: Theme.Spacing.xs)
                    }
                    WashButton(title: "New category", symbol: "plus") { creates = true }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollDismissesKeyboard(.interactively)
            .sheetBar(title) { dismiss() }
            .sheet(isPresented: $creates) {
                CategoryEditor(category: nil, kind: kind, name: query) { choose($0) }
            }
        }
    }

    private func cell(_ category: Category) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex, size: 44)
            Text(category.name)
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.ink)
                .lineLimit(category.name.contains(" ") ? 2 : 1)
                .frame(maxHeight: .infinity, alignment: .top)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .padding(.top, Theme.Spacing.sm)
        .padding(.horizontal, Theme.Spacing.xxs)
        .frame(maxWidth: .infinity)
        .contentShape(.rect)
    }

    private func choose(_ category: Category) {
        pick(category)
        dismiss()
    }
}
