import SwiftData
import SwiftUI

/// The cast of a book. Plus adds a character; swipe a row to delete it.
struct CharactersView: View {
    let book: Book
    @Environment(\.modelContext) private var context
    @State private var showsAdd = false
    @State private var removals = 0

    private var cast: [BookCharacter] { book.characters.filter { !$0.isDeleted }.sorted { $0.createdAt < $1.createdAt } }

    var body: some View {
        List {
            ForEach(cast) { person in
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image(systemName: person.role == .main ? "person.fill" : "person")
                        .font(.title3)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(Theme.accentSoft, in: .circle)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(person.name)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text(person.alias.isEmpty ? "\(person.role.title) character" : "\(person.role.title) character, also \(person.alias)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                        if !person.about.isEmpty {
                            Text(person.about)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                        }
                    }
                }
                .padding(.vertical, Theme.Spacing.xxs)
                .listRowBackground(Theme.surface)
                .swipeActions {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        book.characters.removeAll { $0.persistentModelID == person.persistentModelID }
                        context.delete(person)
                        removals += 1
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background.ignoresSafeArea())
        .overlay {
            if cast.isEmpty {
                ContentUnavailableView {
                    Label("No characters yet", systemImage: "person.2")
                } description: {
                    Text("It looks like you haven't added any characters. You can add one by tapping the + button!")
                } actions: {
                    Button("Add character") { showsAdd = true }
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle("Characters")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add character", systemImage: "plus") { showsAdd = true }
            }
        }
        .sheet(isPresented: $showsAdd) { CharacterSheet(book: book) }
        .sensoryFeedback(.warning, trigger: removals)
        .animation(Motion.quick, value: cast.count)
    }
}
