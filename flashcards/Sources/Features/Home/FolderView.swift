import SwiftData
import SwiftUI

struct FolderView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let folder: Folder
    let zoom: Namespace.ID
    @State private var sheet: HomeSheet?
    @State private var renaming = false
    @State private var confirmsDelete = false
    @State private var pendingArchive: Deck?
    @State private var pendingDelete: Deck?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("\(folder.emoji) \(folder.name)")
                        .font(Theme.Typeface.statement)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(folder.subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    if !ready.isEmpty {
                        PrimaryButton(title: "Study this folder") {
                            router.study = StudyLaunch(cards: ready, scope: .folder(folder))
                        }
                        .padding(.top, Theme.Spacing.xs)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                DeckShelves(decks: folder.liveDecks, zoom: zoom, menu: menu, onNewDeck: newDeck)
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Folder options", systemImage: "ellipsis") {
                    Button("New deck here", systemImage: "plus", action: newDeck)
                    Button("Rename folder", systemImage: "pencil") { renaming = true }
                    Button("Delete folder", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
                .confirmationDialog("Delete this folder?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete folder", role: .destructive, action: deleteFolder)
                } message: {
                    Text("Its decks move back to Home. No cards are deleted.")
                }
            }
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .newDeck(let folder): DeckFormSheet(deck: nil, folder: folder) { router.homePath.append(.deck($0)) }
            case .edit(let deck): DeckFormSheet(deck: deck)
            case .move(let deck): MoveDeckSheet(deck: deck)
            case .addCards(let deck): AddCardsView(deck: deck)
            default: EmptyView()
            }
        }
        .sheet(isPresented: $renaming) { FolderFormSheet(folder: folder) }
        .deckConfirmations(archive: $pendingArchive, delete: $pendingDelete)
    }

    /// The folder goes once its page has slid away, so nothing on screen reads a deleted folder.
    private func deleteFolder() {
        dismiss()
        let doomed = folder
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            context.delete(doomed)
        }
    }

    private var ready: [Card] {
        StudyScope.folder(folder).nextCards(in: context, goal: model.dailyGoal)
    }

    private var menu: DeckMenuActions {
        DeckMenuActions(onAddCards: { sheet = .addCards($0) }, onEdit: { sheet = .edit($0) }, onMove: { sheet = .move($0) },
                        onArchive: { pendingArchive = $0 }, onDelete: { pendingDelete = $0 })
    }

    private func newDeck() {
        guard model.entitled || context.ownDeckCount() < ProLimits.freeDecks else {
            return router.askForPro(.decks) { sheet = .newDeck(folder) }
        }
        sheet = .newDeck(folder)
    }
}
