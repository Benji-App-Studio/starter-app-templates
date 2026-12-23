import SwiftUI

/// Every collection as a cover, two to a row.
struct AllCollectionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var opened: PageCategory?

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "All Collections", onClose: { dismiss() })
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)], spacing: Theme.Spacing.lg) {
                    ForEach(Library.categories) { category in
                        CollectionCover(category: category) { opened = category }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .background(Theme.background)
        .sheet(item: $opened) { category in
            BookSheet(category: category)
        }
    }
}
