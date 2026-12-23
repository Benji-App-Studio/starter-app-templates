import SwiftData
import SwiftUI

/// Swipe actions and the long-press menu every deck row shares.
struct DeckRowActions: ViewModifier {
    let deck: Deck
    let onAddCards: () -> Void
    let onMove: () -> Void
    let onRename: () -> Void
    let onArchive: () -> Void
    let onDelete: () -> Void

    func body(content: Content) -> some View {
        content
            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                Button("Add cards", systemImage: "plus.rectangle.on.rectangle", action: onAddCards)
                    .tint(Theme.accent)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button("Delete", systemImage: "trash", action: onDelete).tint(Theme.danger)
                Button("Archive", systemImage: "archivebox", action: onArchive).tint(Theme.warning)
                ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                .tint(Theme.secondary)
            }
            .contextMenu {
                Button("Add cards", systemImage: "plus.rectangle.on.rectangle", action: onAddCards)
                Button("Rename", systemImage: "pencil", action: onRename)
                Button("Move to…", systemImage: "folder", action: onMove)
                ShareLink(item: deck.export, preview: SharePreview(deck.name)) {
                    Label("Export CSV", systemImage: "square.and.arrow.up")
                }
                Button("Archive", systemImage: "archivebox", action: onArchive)
                Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
            }
    }
}

extension View {
    func deckRowActions(_ deck: Deck, onAddCards: @escaping () -> Void, onMove: @escaping () -> Void,
                        onRename: @escaping () -> Void, onArchive: @escaping () -> Void,
                        onDelete: @escaping () -> Void) -> some View {
        modifier(DeckRowActions(deck: deck, onAddCards: onAddCards, onMove: onMove, onRename: onRename,
                                onArchive: onArchive, onDelete: onDelete))
    }

    /// "Archive this deck?" and "Delete this deck?" for a pending deck.
    func deckConfirmations(archive: Binding<Deck?>, delete: Binding<Deck?>, onDeleted: @escaping () -> Void = {}) -> some View {
        modifier(DeckConfirmations(archive: archive, delete: delete, onDeleted: onDeleted))
    }
}
