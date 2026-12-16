import SwiftData
import SwiftUI

/// CATEGORY: a searchable three-column grid split by dashed lines, with "+ New" in the bar.
struct CategoryPicker: View {
    let kind: CategoryKind
    var excluding: Set<UUID> = []
    let pick: (Category) -> Void

    @Environment(\.dismiss) private var dismiss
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
                        Text(query.isEmpty ? "Every category is already in your budget." : "No category called “\(query)”. Tap New to make it.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                            .multilineTextAlignment(.center)
                            .dashedCard()
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 0) {
                        ForEach(Array(shown.enumerated()), id: \.element.id) { index, category in
                            Button { choose(category) } label: {
                                CategoryCell(category: category)
                            }
                            .buttonStyle(PressStyle())
                            .overlay(alignment: .bottom) { DashedRule().padding(.horizontal, Theme.Spacing.xs) }
                            .overlay(alignment: .trailing) {
                                if index % 3 != 2 { DashedRule(axis: .vertical).padding(.vertical, Theme.Spacing.xs) }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .sheetBar("Category") { dismiss() }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New", systemImage: "plus") { creates = true }
                        .labelStyle(.titleAndIcon)
                        .tint(Theme.accent)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .sheet(isPresented: $creates) {
                CategoryEditor(category: nil, kind: kind) { choose($0) }
            }
        }
    }

    private func choose(_ category: Category) {
        pick(category)
        dismiss()
    }
}
