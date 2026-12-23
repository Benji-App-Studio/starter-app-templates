import SwiftData
import SwiftUI

/// "Archive this deck?" and "Delete this deck?" for a pending deck.
struct DeckConfirmations: ViewModifier {
    @Environment(\.modelContext) private var context
    @Binding var archive: Deck?
    @Binding var delete: Deck?
    let onDeleted: () -> Void
    @State private var showsArchive = false
    @State private var showsDelete = false

    func body(content: Content) -> some View {
        content
            .onChange(of: archive) { _, new in showsArchive = new != nil }
            .onChange(of: delete) { _, new in showsDelete = new != nil }
            .confirmationDialog("Archive this deck?", isPresented: $showsArchive, titleVisibility: .visible, presenting: archive) { deck in
                Button("Archive") {
                    deck.isArchived = true
                    archive = nil
                }
                Button("Cancel", role: .cancel) { archive = nil }
            } message: { _ in
                Text("It leaves Home and stops counting toward today. Restore it any time from the archive.")
            }
            .confirmationDialog("Delete this deck?", isPresented: $showsDelete, titleVisibility: .visible, presenting: delete) { deck in
                Button("Delete", role: .destructive) {
                    context.delete(deck)
                    delete = nil
                    onDeleted()
                }
                Button("Cancel", role: .cancel) { delete = nil }
            } message: { deck in
                Text("\(deck.name) and its \(deck.cards.count) cards will be removed. This action is irreversible.")
            }
    }
}
