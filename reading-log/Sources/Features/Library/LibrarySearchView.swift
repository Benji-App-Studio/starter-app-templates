import SwiftData
import SwiftUI

/// Search the library by title or author. With nothing typed it lists every book.
struct LibrarySearchView: View {
    @Environment(LibraryRouter.self) private var router
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @State private var query = ""

    private var results: [Book] {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return books }
        return books.filter {
            $0.title.localizedCaseInsensitiveContains(text) || $0.author.localizedCaseInsensitiveContains(text)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.xs) {
                ForEach(results) { book in
                    Button {
                        router.path.append(book)
                    } label: {
                        BookRow(book: book)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .overlay {
            if books.isEmpty {
                ContentUnavailableView("No books yet", systemImage: "books.vertical",
                                       description: Text("Books you add appear here."))
            } else if results.isEmpty {
                ContentUnavailableView.search(text: query)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Type a book name or author")
    }
}
