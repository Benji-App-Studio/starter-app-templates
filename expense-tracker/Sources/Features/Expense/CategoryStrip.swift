import SwiftUI

/// The categories in one horizontal strip, running edge to edge under the amount.
struct CategoryStrip: View {
    @Binding var selection: String

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(SpendingCategory.all) { category in
                        CategoryChip(category: category, isSelected: category.id == selection) {
                            selection = category.id
                        }
                        .id(category.id)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .onAppear { proxy.scrollTo(selection, anchor: .center) }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
