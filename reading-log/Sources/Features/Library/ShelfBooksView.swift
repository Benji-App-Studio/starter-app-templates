import SwiftData
import SwiftUI

/// The books on one shelf, as a grid.
struct ShelfBooksView: View {
    let filter: ShelfFilter
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]

    private var shown: [Book] { books.filter(filter.includes) }

    var body: some View {
        ScrollView {
            BookGrid(books: shown)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
        }
        .overlay {
            if shown.isEmpty {
                ContentUnavailableView("No books on this shelf", systemImage: "books.vertical",
                                       description: Text("Books show up here when their status or shelves match."))
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(filter.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
