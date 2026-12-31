import SwiftUI

/// What the long-press menu of a box can do. The page that shows the box carries it out.
struct DeckMenuActions {
    let onAddCards: (Deck) -> Void
    let onEdit: (Deck) -> Void
    let onMove: (Deck) -> Void
    let onArchive: (Deck) -> Void
    let onDelete: (Deck) -> Void
}

struct DeckMenu: View {
    let deck: Deck
    let actions: DeckMenuActions

    var body: some View {
        Button("Add cards", systemImage: "plus.rectangle.on.rectangle") { actions.onAddCards(deck) }
        Button("Name and cover", systemImage: "pencil") { actions.onEdit(deck) }
        Button("Move to…", systemImage: "folder") { actions.onMove(deck) }
        ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
            Label("Export CSV", systemImage: "square.and.arrow.up")
        }
        Button("Archive", systemImage: "archivebox") { actions.onArchive(deck) }
        Button("Delete", systemImage: "trash", role: .destructive) { actions.onDelete(deck) }
    }
}

extension View {
    /// "Archive this deck?" and "Delete this deck?" for a pending deck.
    func deckConfirmations(archive: Binding<Deck?>, delete: Binding<Deck?>) -> some View {
        modifier(DeckConfirmations(archive: archive, delete: delete))
    }
}
