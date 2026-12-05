import SwiftData
import SwiftUI

/// My Books: the top bar (add, shelves, options, search, Get Pro), the shelf being shown, and the
/// books as one big card per page or as a grid.
struct BooksView: View {
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @State private var page: PersistentIdentifier?

    private var shown: [Book] { model.library.apply(to: books) }

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            VStack(spacing: 0) {
                LibraryTopBar(bookCount: books.count)
                if let active = model.activeSession, let book = running(active) {
                    ActiveSessionBar(session: active, book: book) { router.session = book }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.bottom, Theme.Spacing.xs)
                        .transition(.opacity)
                }
                content
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Book.self) { BookDetailView(book: $0) }
            .navigationDestination(for: LibraryRoute.self) { route in
                switch route {
                case .search: LibrarySearchView()
                case .shelves: ShelvesView()
                case let .shelf(filter): ShelfBooksView(filter: filter)
                case let .notes(book, kind): NotesView(book: book, kind: kind)
                case let .characters(book): CharactersView(book: book)
                case let .sessions(book): BookSessionsView(book: book)
                }
            }
            .animation(Motion.quick, value: model.activeSession == nil)
        }
    }

    @ViewBuilder private var content: some View {
        if books.isEmpty {
            LibraryEmptyState(
                title: "Your shelves are empty",
                text: "Add the book you're reading, then start a session when you sit down with it.",
                action: "Add a book"
            ) { router.addBook(count: books.count, model: model) }
        } else if shown.isEmpty {
            LibraryEmptyState(
                title: "Nothing on this shelf",
                text: "No book matches \(model.library.shelf.title) with the current options.",
                action: "Show all books"
            ) {
                model.library.shelf = .all
                model.library.hidesFinished = false
                model.library.hidesUnstarted = false
                model.library.hidesAbandoned = false
            }
        } else if model.library.showsGrid {
            ScrollView {
                BookGrid(books: shown)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.md)
            }
            .scrollIndicators(.hidden)
        } else {
            VStack(spacing: Theme.Spacing.xs) {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: 0) {
                        ForEach(shown) { book in
                            BookHeroCard(book: book)
                                .containerRelativeFrame(.horizontal)
                                .id(book.persistentModelID)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: $page)
                .scrollIndicators(.hidden)
                PageDots(count: shown.count, index: shown.firstIndex { $0.persistentModelID == page } ?? 0)
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .sensoryFeedback(.selection, trigger: page) { old, new in old != nil && new != nil }
            .onChange(of: model.library) { _, _ in page = shown.first?.persistentModelID }
        }
    }

    private func running(_ active: ActiveSession) -> Book? {
        books.first { $0.title == active.bookTitle && $0.addedAt == active.bookAddedAt }
    }
}
