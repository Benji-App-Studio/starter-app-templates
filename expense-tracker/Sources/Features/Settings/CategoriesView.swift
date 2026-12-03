import SwiftData
import SwiftUI

/// CATEGORIES: expense and income categories. Tap to edit or delete, drag the handle to reorder.
struct CategoriesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Category.order) private var categories: [Category]
    @State private var editing: Category?
    @State private var creating: CategoryKind?

    var body: some View {
        List {
            Text("Tap a category to edit or delete it. Touch and hold to reorder.")
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.secondary)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            ForEach(CategoryKind.allCases) { kind in
                Section {
                    ForEach(categories.filter { $0.kind == kind }) { category in
                        Button { editing = category } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                CategoryDisc(symbol: category.symbol, colorIndex: category.colorIndex)
                                Text(category.name)
                                    .font(Theme.Typeface.body)
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                SettingsChevron()
                            }
                            .frame(minHeight: Theme.Size.hit)
                            .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .listRowBackground(Color.clear)
                    }
                    .onMove { move(kind: kind, from: $0, to: $1) }
                    Button("New \(kind.title.lowercased()) category", systemImage: "plus") { creating = kind }
                        .foregroundStyle(Theme.accent)
                        .listRowBackground(Color.clear)
                } header: {
                    CaptionText(kind.title)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .toolbar {
            ToolbarItem(placement: .principal) { NavTitle("Categories") }
        }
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
