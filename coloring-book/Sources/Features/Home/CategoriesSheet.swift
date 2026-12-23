import SwiftUI

/// The list behind Home's "Categories": pick a collection and the Library opens on it.
struct CategoriesSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Categories", onClose: { dismiss() })
            ScrollView {
                VStack(spacing: 0) {
                    row("Favorites", filter: .favorites)
                    ForEach(Library.categories) { category in
                        Divider().padding(.leading, Theme.Spacing.md)
                        row(category.title, filter: .category(category.id))
                    }
                }
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .background(Theme.well)
    }

    private func row(_ title: String, filter: LibraryFilter) -> some View {
        RowButton(title: title) {
            model.libraryFilter = filter
            model.tab = .library
            dismiss()
        }
    }
}
