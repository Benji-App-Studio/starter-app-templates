import SwiftData
import SwiftUI

/// "Manage your shelves": every shelf as a card with its newest cover and a count. The reader can
/// add shelves and, in Edit, delete the ones they made. The four status shelves cannot be deleted.
struct ShelvesView: View {
    @Environment(AppModel.self) private var model
    @Environment(LibraryRouter.self) private var router
    @Environment(\.modelContext) private var context
    @Query(sort: \Book.addedAt, order: .reverse) private var books: [Book]
    @Query(sort: \Shelf.createdAt) private var shelves: [Shelf]
    @State private var query = ""
    @State private var isEditing = false
    @State private var showsAdd = false
    @State private var newName = ""
    @State private var doomed: Shelf?
    @State private var confirmsDelete = false
    @State private var removals = 0
    @State private var additions = 0

    private let columns = [GridItem(.adaptive(minimum: Theme.Size.gridCoverWidth), spacing: Theme.Spacing.md, alignment: .top)]

    private var filters: [ShelfFilter] {
        let all: [ShelfFilter] = [.all] + BookStatus.allCases.map { .status($0) } + shelves.map { .custom($0.name) }
        let text = query.trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? all : all.filter { $0.title.localizedCaseInsensitiveContains(text) }
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                ForEach(filters, id: \.self) { filter in
                    shelfCard(filter)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .overlay {
            if filters.isEmpty { ContentUnavailableView.search(text: query) }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("Shelves")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Type a shelf name")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !shelves.isEmpty {
                    Button(isEditing ? "Done" : "Edit") { isEditing.toggle() }
                }
                Button("Add shelf", systemImage: "plus", action: startAdding)
            }
        }
        .alert("Add new shelf", isPresented: $showsAdd) {
            TextField("Shelf name", text: $newName)
            Button("Add", action: add)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Pick the shelf for a book in its Edit form.")
        }
        .alert("Delete this shelf?", isPresented: $confirmsDelete, presenting: doomed) { shelf in
            Button("Delete", role: .destructive) { delete(shelf) }
            Button("Cancel", role: .cancel) {}
        } message: { shelf in
            Text("\(shelf.name) is removed. Its books stay in your library.")
        }
        .sensoryFeedback(.warning, trigger: removals)
        .sensoryFeedback(.success, trigger: additions)
        .animation(Motion.quick, value: isEditing)
    }

    private func shelfCard(_ filter: ShelfFilter) -> some View {
        let onShelf = books.filter(filter.includes)
        let custom: Shelf? = if case let .custom(name) = filter { shelves.first { $0.name == name } } else { nil }
        return Button {
            if isEditing, let custom {
                doomed = custom
                confirmsDelete = true
            } else {
                router.path.append(LibraryRoute.shelf(filter))
            }
        } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Group {
                    if let first = onShelf.first {
                        BookCover(book: first, width: Theme.Size.gridCoverWidth)
                    } else {
                        RoundedRectangle(cornerRadius: Theme.Radius.cover)
                            .fill(Theme.well)
                            .frame(width: Theme.Size.gridCoverWidth, height: Theme.Size.gridCoverWidth / Theme.coverRatio)
                            .overlay {
                                Image(systemName: "books.vertical")
                                    .font(.title2)
                                    .foregroundStyle(Theme.muted)
                            }
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if isEditing, custom != nil {
                        Image(systemName: "minus.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(Theme.onAccent, Theme.danger)
                            .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.xs)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                Text(filter.title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Text("\(onShelf.count) book\(onShelf.count == 1 ? "" : "s")")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            .frame(width: Theme.Size.gridCoverWidth, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(filter.title), \(onShelf.count) book\(onShelf.count == 1 ? "" : "s")")
        .accessibilityHint(isEditing && custom != nil ? "Deletes the shelf" : "Opens the shelf")
    }

    private func startAdding() {
        if !model.entitled && shelves.count >= LibraryConfig.freeShelfLimit {
            model.lockedTap()
        } else {
            newName = ""
            showsAdd = true
        }
    }

    private func add() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        let taken = BookStatus.allCases.map(\.title) + shelves.map(\.name) + ["All Books"]
        guard !name.isEmpty, !taken.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) else { return }
        context.insert(Shelf(name: name))
        additions += 1
    }

    private func delete(_ shelf: Shelf) {
        for book in books where book.shelves.contains(shelf.name) {
            book.shelves.removeAll { $0 == shelf.name }
        }
        if model.library.shelf == .custom(shelf.name) { model.library.shelf = .all }
        context.delete(shelf)
        removals += 1
        if shelves.count <= 1 { isEditing = false }
    }
}
