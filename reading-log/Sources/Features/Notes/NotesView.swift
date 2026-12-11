import SwiftData
import SwiftUI

/// A book's quotes, thoughts or words. Plus adds one; swipe a row to delete it.
struct NotesView: View {
    let book: Book
    let kind: NoteKind
    @Environment(\.modelContext) private var context
    @State private var showsAdd = false
    @State private var removals = 0

    private var notes: [BookNote] { book.notes(of: kind) }

    var body: some View {
        List {
            ForEach(notes) { note in
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: kind.symbol)
                            .foregroundStyle(Theme.accent)
                        Text("Written on \(note.createdAt.formatted(date: .long, time: .omitted))")
                            .foregroundStyle(Theme.muted)
                        if let page = note.page {
                            Spacer(minLength: Theme.Spacing.xs)
                            Text("p. \(page)").foregroundStyle(Theme.muted).monospacedDigit()
                        }
                    }
                    .font(Theme.Typeface.caption)
                    Text(note.text)
                        .font(kind == .quote ? Theme.Typeface.title3.italic() : Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if !note.detail.isEmpty {
                        Text(note.detail)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                }
                .padding(.vertical, Theme.Spacing.xxs)
                .listRowBackground(Theme.surface)
                .swipeActions {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        book.notes.removeAll { $0.persistentModelID == note.persistentModelID }
                        context.delete(note)
                        removals += 1
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if notes.isEmpty {
                ContentUnavailableView {
                    Label("No \(kind.plural.lowercased()) yet", systemImage: kind.symbol)
                } description: {
                    Text("It looks like you haven't added any. You can add one by tapping the + button!")
                } actions: {
                    Button("Add \(kind.title.lowercased())") { showsAdd = true }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle(kind.plural)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add \(kind.title.lowercased())", systemImage: "plus") { showsAdd = true }
            }
        }
        .sheet(isPresented: $showsAdd) { NoteSheet(book: book, kind: kind, page: book.currentPage) }
        .sensoryFeedback(.warning, trigger: removals)
        .animation(Motion.quick, value: notes.count)
    }
}
