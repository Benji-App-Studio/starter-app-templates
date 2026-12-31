import SwiftData
import SwiftUI

/// Puts folders and boxes in another order by dragging.
struct ArrangeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Deck> { !$0.isArchived && $0.folder == nil }, sort: \Deck.sortIndex) private var decks: [Deck]
    @Query(sort: \Folder.sortIndex) private var folders: [Folder]

    var body: some View {
        NavigationStack {
            List {
                if !folders.isEmpty {
                    Section("Folders") {
                        ForEach(folders) { Text("\($0.emoji)  \($0.name)") }
                            .onMove(perform: moveFolders)
                    }
                }
                Section("Decks") {
                    ForEach(decks) { deck in
                        HStack(spacing: Theme.Spacing.sm) {
                            DeckIcon(cover: deck.cover, size: 32)
                            Text(deck.name).foregroundStyle(Theme.ink)
                        }
                    }
                    .onMove(perform: moveDecks)
                }
            }
            .environment(\.editMode, .constant(.active))
            .listPage()
            .navigationTitle("Change the order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done", systemImage: "checkmark") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
        .haptic(.selection, trigger: decks)
    }

    private func moveDecks(from source: IndexSet, to destination: Int) {
        var ordered = decks
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, deck) in ordered.enumerated() { deck.sortIndex = index }
    }

    private func moveFolders(from source: IndexSet, to destination: Int) {
        var ordered = folders
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, folder) in ordered.enumerated() { folder.sortIndex = index }
    }
}
