import SwiftData
import SwiftUI

struct FolderView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var folder: Folder
    @State private var sheet: HomeSheet?
    @State private var renaming = false
    @State private var confirmsDelete = false
    @State private var pendingArchive: Deck?
    @State private var pendingDelete: Deck?

    var body: some View {
        List {
            if folder.liveDecks.isEmpty {
                EmptyStateView(art: "art-stack", title: "No decks here yet",
                               message: "Create a deck in this folder, or move one in from Home.",
                               actionTitle: "New deck") { newDeck() }
                    .listRowBackground(Color.clear)
            } else {
                Section {
                    ForEach(folder.liveDecks) { deck in
                        NavigationLink(value: HomeRoute.deck(deck)) { DeckRow(deck: deck) }
                            .deckRowActions(deck,
                                            onAddCards: { sheet = .addCards(deck) },
                                            onMove: { sheet = .move(deck) },
                                            onRename: { sheet = .rename(deck) },
                                            onArchive: { pendingArchive = deck },
                                            onDelete: { pendingDelete = deck })
                    }
                } header: {
                    SectionLabel(text: "Decks")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("\(folder.emoji) \(folder.name)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Folder options", systemImage: "ellipsis") {
                    Button("New deck here", systemImage: "plus", action: newDeck)
                    Button("Rename folder", systemImage: "pencil") { renaming = true }
                    Button("Delete folder", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .newDeck(let folder): DeckFormSheet(deck: nil, folder: folder) { router.homePath.append(.deck($0)) }
            case .rename(let deck): DeckFormSheet(deck: deck)
            case .move(let deck): MoveDeckSheet(deck: deck)
            case .addCards(let deck): AddCardsView(deck: deck)
            default: EmptyView()
            }
        }
        .sheet(isPresented: $renaming) { FolderFormSheet(folder: folder) }
        .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
        .confirmationDialog("Delete this folder?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete folder", role: .destructive) {
                context.delete(folder)
                dismiss()
            }
        } message: {
            Text("Its decks move back to Home. No cards are deleted.")
        }
    }

    private func newDeck() {
        guard model.entitled || context.liveDeckCount() < ProLimits.freeDecks else {
            router.showsPaywall = true
            return
        }
        sheet = .newDeck(folder)
    }
}
